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

# the multiples of P-256's generator, 151 KB that don't compress: it's multiplied as any other point then
edit("crypto/ec/ecp_nistz256.c", sub { s/preComputedTable = ecp_nistz256_precomputed;/preComputedTable = NULL;/ and s/\Qif (preComputedTable == NULL && ecp_nistz256_is_affine_G(generator))\E/if (0)/ });
edit("crypto/ec/asm/ecp_nistz256-x86_64.pl", sub { s/^while \(\@line=splice\(\@arr,0,16\)\) \{\n.*?^\}\n//ms and s/align=4096|\.align\t4096\n(?=ecp_nistz256_precomputed)//g });
edit("crypto/ec/asm/ecp_nistz256-armv8.pl", sub { s/^for\(1\.\.37\) \{/for(()) {/m and s/^\.align\t12\n(?=ecp_nistz256_precomputed)/.align\t4\n/m or die "ecp_nistz256" });

# what the provider has
edit("providers/baseprov.c", sub { s/^#include "encoders\.inc"\n//m });
edit("providers/defltprov.c", sub {
  s/^#include "encoders\.inc"\n//m or die "encoders";   # keys and certificates are only read
  for my $name (qw(CSHAKE_KECCAK KECCAK CSHAKE KMAC AES_\d+_XTS AES_\d+_OFB AES_\d+_CFB\d? AES_\d+_CBC_CTS AES_\d+_WRAP AES_\d+_CBC_HMAC DES_EDE3_(?:ECB|OFB|CFB\d?) DES3_WRAP DES_EDE_(?:ECB|CBC|OFB|CFB) HASH_DRBG HMAC_DRBG TEST_RAND)) {
    s/^    (?:ALGC?\(|\{ )PROV_NAMES_$name(?:_\w+)?,.*?(?:\)|\}),?\n//gms or die "openssl-less.pl: no $name\n" } });

# names for ciphers and digests: those of encrypted keys
edit("crypto/evp/c_allc.c", sub { s/^ +EVP_add_cipher\(EVP_(?!des_ede3_cbc\(|aes_\d+_cbc\(|aes_\d+_gcm\().*?\);\n//gms; s/^ +EVP_add_cipher_alias\(.*?\);\n//gms });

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
