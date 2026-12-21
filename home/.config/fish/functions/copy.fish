function copy --description 'Copy a file or stdin to the Wayland clipboard; confirm on stderr'
    set -l usage 'Usage: copy FILE or COMMAND | copy'

    if test (count $argv) -eq 1; and contains -- "$argv[1]" -h --help
        printf '%s\n%s\n' "$usage" 'Copy file contents or stdin to the Wayland clipboard. Confirmation goes to stderr.'
        return 0
    end

    if test (count $argv) -gt 1; or begin; test (count $argv) -eq 0; and isatty stdin; end
        printf '%s\n' "$usage" >&2
        return 1
    end

    if not command -q wl-copy
        printf '%s\n' 'copy: wl-copy not found (install wl-clipboard)' >&2
        return 1
    end

    if test (count $argv) -eq 0
        command wl-copy; or return $status
        printf '%s\n' 'copied stdin to clipboard' >&2
        return 0
    end

    set -l input "$argv[1]"
    if not test -f "$input"; or not test -r "$input"
        printf 'copy: not a readable file: %s\n' "$input" >&2
        return 1
    end

    set -l mime (command file --mime-type -bL -- "$input"); or return $status
    if string match -q 'text/*' -- "$mime"
        set mime text/plain
    end

    command wl-copy --type "$mime" < "$input"; or return $status
    printf 'copied %s (%s)\n' "$(path basename -- "$input")" "$mime" >&2
end
