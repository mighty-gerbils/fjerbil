;;; completion-text.scm: the fixed parts of the completion scripts, from clap_complete 4.6.11 (MIT OR Apache-2.0). <<name>> is filled in by completion.ss.
((bash "_<<fn_name>>() {
    local i cur prev opts cmd
    COMPREPLY=()
    if [[ \"${BASH_VERSINFO[0]}\" -ge 4 ]]; then
        cur=\"$2\"
    else
        cur=\"${COMP_WORDS[COMP_CWORD]}\"
    fi
    prev=\"$3\"
    cmd=\"\"
    opts=\"\"

    for i in \"${COMP_WORDS[@]:0:COMP_CWORD}\"
    do
        case \"${cmd},${i}\" in
            \",$1\")
                cmd=\"<<cmd>>\"
                ;;<<subcmds>>
            *)
                ;;
        esac
    done

    case \"${cmd}\" in
        <<cmd>>)
            opts=\"<<name_opts>>\"
            if [[ ${cur} == -* || ${COMP_CWORD} -eq 1 ]] ; then
                COMPREPLY=( $(compgen -W \"${opts}\" -- \"${cur}\") )
                return 0
            fi
            case \"${prev}\" in<<name_opts_details>>
                *)
                    COMPREPLY=()
                    ;;
            esac
            COMPREPLY=( $(compgen -W \"${opts}\" -- \"${cur}\") )
            return 0
            ;;<<subcmd_details>>
    esac
}

if [[ \"${BASH_VERSINFO[0]}\" -eq 4 && \"${BASH_VERSINFO[1]}\" -ge 4 || \"${BASH_VERSINFO[0]}\" -gt 4 ]]; then
    complete -F _<<fn_name>> -o nosort -o bashdefault -o default <<name>>
else
    complete -F _<<fn_name>> -o bashdefault -o default <<name>>
fi
")
(bash-command "<<subcmd>>)
            opts=\"<<sc_opts>>\"
            if [[ ${cur} == -* || ${COMP_CWORD} -eq <<level>> ]] ; then
                COMPREPLY=( $(compgen -W \"${opts}\" -- \"${cur}\") )
                return 0
            fi
            case \"${prev}\" in<<opts_details>>
                *)
                    COMPREPLY=()
                    ;;
            esac
            COMPREPLY=( $(compgen -W \"${opts}\" -- \"${cur}\") )
            return 0
            ;;")
(fish "# Print an optspec for argparse to handle cmd's options that are independent of any subcommand.
function <<optspecs_fn_name>>
    string join \\n<<optspecs>>
end

function <<needs_fn_name>>
    # Figure out if the current invocation already has a command.
    set -l cmd (commandline -opc)
    set -e cmd[1]
    argparse -s (<<optspecs_fn_name>>) -- $cmd 2>/dev/null
    or return
    if set -q argv[1]
        # Also print the command, so this can be used to figure out what it is.
        echo $argv[1]
        return 1
    end
    return 0
end

function <<using_fn_name>>
    set -l cmd (<<needs_fn_name>>)
    test -z \"$cmd\"
    and return 1
    contains -- $cmd[1] $argv
end

")
(elvish "
use builtin;
use str;

set edit:completion:arg-completer[<<bin_name>>] = {|@words|
    fn spaces {|n|
        builtin:repeat $n ' ' | str:join ''
    }
    fn cand {|text desc|
        edit:complex-candidate $text &display=$text' '(spaces (- 14 (wcswidth $text)))$desc
    }
    var command = '<<bin_name>>'
    for word $words[1..-1] {
        if (str:has-prefix $word '-') {
            break
        }
        set command = $command';'$word
    }
    var completions = [<<subcommands_cases>>
    ]
    $completions[$command]
}
")
(power-shell "
using namespace System.Management.Automation
using namespace System.Management.Automation.Language

Register-ArgumentCompleter -Native -CommandName '<<bin_name>>' -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    $commandElements = $commandAst.CommandElements
    $command = @(
        '<<bin_name>>'
        for ($i = 1; $i -lt $commandElements.Count; $i++) {
            $element = $commandElements[$i]
            if ($element -isnot [StringConstantExpressionAst] -or
                $element.StringConstantType -ne [StringConstantType]::BareWord -or
                $element.Value.StartsWith('-') -or
                $element.Value -eq $wordToComplete) {
                break
        }
        $element.Value
    }) -join ';'

    $completions = @(switch ($command) {<<subcommands_cases>>
    })

    $completions.Where{ $_.CompletionText -like \"$wordToComplete*\" } |
        Sort-Object -Property ListItemText
}
")
(zsh "#compdef <<name>>

autoload -U is-at-least

_<<name>>() {
    typeset -A opt_args
    typeset -a _arguments_options
    local ret=1

    if is-at-least 5.2; then
        _arguments_options=(-s -S -C)
    else
        _arguments_options=(-s -C)
    fi

    local context curcontext=\"$curcontext\" state line
    <<initial_args>><<subcommands>>
}

<<subcommand_details>>

if [ \"$funcstack[1]\" = \"_<<name>>\" ]; then
    _<<name>> \"$@\"
else
    compdef _<<name>> <<name>>
fi
")
(zsh-commands "(( $+functions[_<<bin_name_underscore>>_commands] )) ||
_<<bin_name_underscore>>_commands() {
    local commands; commands=(<<subcommands_and_args>>)
    _describe -t commands '<<bin_name>> commands' commands \"$@\"
}")
(zsh-case "
    case $state in
    (<<name>>)
        words=($line[<<pos>>] \"${words[@]}\")
        (( CURRENT += 1 ))
        curcontext=\"${curcontext%:*:*}:<<name_hyphen>>-command-$line[<<pos>>]:\"
        case $line[<<pos>>] in
            <<subcommands>>
        esac
    ;;
esac")
)
