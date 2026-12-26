#!/usr/bin/env perl
# openssl-less.pl: in the source of OpenSSL, before it's made: leaves out what no TLS client uses and what Configure has no option for.
# Whatever TLS offers or a system's openssl.cnf can name stays: groups, ciphers, signatures. It stops when something isn't there any more.
use strict; use warnings;

sub edit { my ($file, $do) = @_; open my $f, '<', $file or die "$file: $!"; local $/; local $_ = <$f>; close $f; my $old = $_; $do->();
  die "openssl-less.pl: nothing to change in $file\n" if $_ eq $old; open $f, '>', $file or die "$file: $!"; print $f $_; close $f }

# a second one for processors with AVX-512 or AVX-IFMA: of AES-GCM (0.7 MB unpacked), AES-XTS (nobody has it then) and RSA with a private key
edit("crypto/modes/asm/aes-gcm-avx512.pl", sub { s/^if \(\$avx512vaes>0\) \{/if (0) {/m });
edit("crypto/aes/asm/aesni-xts-avx512.pl", sub { s/^if \(\$avx512vaes\) \{/if (0) {/m });
for my $bits (2, 3, 4) { for my $x (['avx512', 'avx512ifma'], ['avxifma', 'avxifma']) {
  edit("crypto/bn/asm/rsaz-${bits}k-$x->[0].pl", sub { s/^if \(\$$x->[1]>0\) \{\{\{/if (0) {{{/m }) } }

# the ways for AVX of what SSE and the processors' own instructions (AES-NI, SHA-NI) do already at more than 0.5 GB/s, and AES for processors with SSSE3 only (vpaes does it)
for my $x (qw(sha/asm/sha1 sha/asm/sha512 chacha/asm/chacha poly1305/asm/poly1305 modes/asm/aesni-gcm modes/asm/ghash)) {
  edit("crypto/$x-x86_64.pl", sub { s/^(?=open OUT)/\$avx = 0;\n/m }) }
edit("crypto/bn/asm/rsaz-avx2.pl", sub { s/^(?=open OUT)/\$avx = 0;\n/m });

# the multiples of P-256's generator, 151 KB that don't compress: it's multiplied as any other point then
edit("crypto/ec/ecp_nistz256.c", sub { s/preComputedTable = ecp_nistz256_precomputed;/preComputedTable = NULL;/ and s/\Qif (preComputedTable == NULL && ecp_nistz256_is_affine_G(generator))\E/if (0)/ });
edit("crypto/ec/asm/ecp_nistz256-x86_64.pl", sub { s/^while \(\@line=splice\(\@arr,0,16\)\) \{\n.*?^\}\n//ms and s/align=4096|\.align\t4096\n(?=ecp_nistz256_precomputed)//g });
edit("crypto/ec/asm/ecp_nistz256-armv8.pl", sub { s/^for\(1\.\.37\) \{/for(()) {/m and s/^\.align\t12\n(?=ecp_nistz256_precomputed)/.align\t4\n/m or die "ecp_nistz256" });

# the same for Curve25519, 30 KB: a key for one connection is made without it, and Ed25519 makes it when it signs, in a few milliseconds (from one thread)
edit("crypto/ec/curve25519.c", sub {
  s/^static const ge_precomp k25519Precomp\[32\]\[8\] = \{\n.*?^\};\n/static ge_precomp k25519Precomp[32][8];\nstatic void make_precomp(void);\n/ms or die "k25519Precomp";
  s/^static void ge_scalarmult_base\(ge_p3 \*h, const uint8_t \*a\)\n\{\n.*?;\n\n\K/    make_precomp();\n/ms or die "ge_scalarmult_base";
  s/^(static const ge_precomp Bi\[8\] = \{\n.*?^\};\n)/$1 . <<'END'/mse or die "Bi";

static void make_precomp(void)
{
    static int done;
    ge_p3 p, q;
    ge_p1p1 r;
    ge_cached c;
    fe z, x, y;
    int i, j;

    if (done)
        return;
    ge_p3_0(&p);
    ge_madd(&r, &p, &Bi[0]);
    ge_p1p1_to_p3(&p, &r);
    for (i = 0; i < 32; i++) {
        ge_p3_to_cached(&c, &p);
        q = p;
        for (j = 0; j < 8; j++) {
            ge_precomp *t = &k25519Precomp[i][j];

            fe_invert(z, q.Z);
            fe_mul(x, q.X, z);
            fe_mul(y, q.Y, z);
            fe_add(t->yplusx, y, x);
            fe_sub(t->yminusx, y, x);
            fe_mul(z, x, y);
            fe_mul(t->xy2d, z, d2);
            ge_add(&r, &q, &c);
            ge_p1p1_to_p3(&q, &r);
        }
        for (j = 0; j < 8; j++) {
            ge_p3_dbl(&r, &p);
            ge_p1p1_to_p3(&p, &r);
        }
    }
    done = 1;
}
END
  s/^void ossl_x25519_public_from_private\(.*?^\{\n\K.*?(?=^\})/    static const uint8_t nine[32] = { 9 };\n\n    x25519_scalar_mult(out_public_value, private_key, nine);\n/ms or die "ossl_x25519_public_from_private" });

# what the provider has
edit("providers/baseprov.c", sub { s/^#include "encoders\.inc"\n//m });
edit("providers/defltprov.c", sub {
  s/^#include "encoders\.inc"\n//m or die "encoders";   # keys and certificates are only read
  for my $name (qw(CSHAKE_KECCAK KECCAK CSHAKE KMAC AES_\d+_XTS AES_\d+_OFB AES_\d+_CFB\d? AES_\d+_CBC_CTS AES_\d+_WRAP AES_\d+_CBC_HMAC DES_EDE3_(?:ECB|OFB|CFB\d?) DES3_WRAP DES_EDE_(?:ECB|CBC|OFB|CFB) HASH_DRBG HMAC_DRBG TEST_RAND)) {
    s/^    (?:ALGC?\(|\{ )PROV_NAMES_$name(?:_\w+)?,.*?(?:\)|\}),?\n//gms or die "openssl-less.pl: no $name\n" } });

# names for ciphers and digests: those of encrypted keys
edit("crypto/evp/c_allc.c", sub { s/^ +EVP_add_cipher\(EVP_(?!des_ede3_cbc\(|aes_\d+_cbc\(|aes_\d+_gcm\().*?\);\n//gms; s/^ +EVP_add_cipher_alias\(.*?\);\n//gms });

# names of objects: those that the code uses, ciphers and the parts of a name in a certificate. Not SET's, GOST's, S/MIME's, those of old directories, …: such a number is shown as a number
my (%used, %start); my @look = qw(crypto ssl providers include);
while (defined(my $x = shift @look)) {
  next if $x =~ m{^crypto/(?:cmp|cms|crmf|ct|ess|ts)$};   # not made
  if (-d $x) { opendir my $d, $x or die "$x: $!"; push @look, map { "$x/$_" } grep { !/^\./ } readdir $d }
  elsif ($x =~ /\.(?:c|h|inc|in)$/ && $x !~ /obj_(?:mac|dat|xref)/) { open my $f, '<', $x or die "$x: $!"; local $/; my $t = <$f>; $used{$1} = 1 while $t =~ /\b(?:NID|SN|LN|OBJ)_(\w+)/g;
    $start{$1} = 1 while $t =~ /\bNID_(\w+)##/g; if ($t =~ /\bNID_##/) { $used{$_} = 1 for $t =~ /\w+/g } } }   # macros put names together
die "openssl-less.pl: only " . keys(%used) . " objects\n" if keys %used < 400;
my $used = join ' ', grep { /^[a-zA-Z]/ } sort keys %used; my $start = join '|', 'aes_', 'des_', sort keys %start;
edit("crypto/objects/obj_dat.pl", sub { s/^my \$n = \$a\[\$#a\] \+ 1;\n\K/<<"END"/me });
my %used = map { \$_ => 1 } qw($used);
for (keys %nid) { my \$x = \$nid{\$_}; delete \$nid{\$_} unless \$used{\$x} || \$x =~ m{^(?:$start|sha|md5|pbe|rsa|hmac|undef|userId|uniqueIdentifier)} || (\$objd{"OBJ_\$x"} // '') =~ m{^2L,5L,4L,} }
END

# extensions of certificates: those that checking one looks at
edit("crypto/x509/standard_exts.h", sub { s/^    &ossl_v3_(?!nscert|skey_id|key_usage|alt|bcons|crl_num|cpols|akey_id|crld|ext_ku|delta_crl|crl_reason|crl_invdate|policy_|name_constraints|inhibit_anyp|idp|freshest_crl)\w+(?:\[\d\])?,\n//gm });

# the server's side of TLS: nothing accepts connections. Two of its functions are the client's too, when a server asks for a certificate
my $shared = '';
for my $file ("ssl/statem/statem_srvr.c", "ssl/statem/extensions_srvr.c") {
  edit($file, sub { while (s/^(int tls_parse_ctos_sig_algs(?:_cert)?\(.*?^\}\n)//ms) { $shared .= $1 }
    my @names = /^(?!static|typedef|else|return)[a-zA-Z_][\w *]*?\b(\w+)\([^;{]*?\)\n\{/gm; die "openssl-less.pl: $file\n" if @names < 15;
    $_ = join '', map { "long $_(void);\nlong $_(void) { return 0; }\n" } @names }) }
die "openssl-less.pl: no sig_algs\n" if 2 != (() = $shared =~ /^int /gm);
edit("ssl/statem/extensions_clnt.c", sub { $_ .= $shared });
