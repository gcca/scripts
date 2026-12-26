function _dg_projects
    # Linked worktrees have a .git file instead of a directory.
    set -l markers ~/Developer/*/.git
    set -q markers[1]; or return 0
    path dirname -- $markers | path basename
end

function _dg_remote -a dir
    set -l url (git -C "$dir" remote get-url origin 2>/dev/null)
    or begin
        echo "no remote"
        return
    end
    # Hide credentials embedded in HTTPS remotes.
    string replace -r '^(https?://)[^/]+@' '$1' -- "$url"
    return 0
end

function _dg_completions
    for project in (_dg_projects)
        printf '%s\t%s\n' "$project" (_dg_remote "$HOME/Developer/$project")
    end
end

# Resolve relative interpreter paths from the project directory.
function _dg_environment
    if test -f .pdm-python
        set -l python (string trim <.pdm-python)
        if test (count $python) -eq 1; and test -x "$python"
            set -l bin (path dirname -- "$python")
            if test -f "$bin/activate.fish"
                path dirname -- "$bin"
                return
            end
        end
        echo "dg: invalid environment in $PWD/.pdm-python, falling back to e/15" >&2
    end
    echo "$HOME/Developer/e/15"
end

function _dg_preview -a project
    cd "$HOME/Developer/$project"; or return 1
    set -l branch (git branch --show-current)
    if test -z "$branch"
        set branch (git rev-parse --short HEAD)
    end
    printf 'Branch       %s\nRemote       %s\n' "$branch" (_dg_remote .)
    printf 'Environment  %s\n' (_dg_environment)
    printf '\nRecent commits\n'
    git log -3 --oneline
    printf '\nWorking tree\n'
    git --no-optional-locks status --short
end

function dg -d "Go to development directory"
    set -l project $argv[1]
    if not set -q argv[1]
        set -l projects (_dg_projects)
        if not set -q projects[1]
            echo "dg: no Git projects in $HOME/Developer" >&2
            return 1
        end

        # fzf runs previews in a separate shell. Pass the selection as data.
        set -lx DG_PREVIEW (functions _dg_remote _dg_environment _dg_preview | string collect)
        set DG_PREVIEW (string join \n -- "$DG_PREVIEW" '_dg_preview "$argv[1]"' | string collect)
        set project (printf '%s\n' $projects | fzf --no-multi --preview 'fish -N -c "$DG_PREVIEW" {}')
        or return $status
    end
    test -n "$project"; or return 1
    cd "$HOME/Developer/$project"; or return 1

    set -l activate (_dg_environment)/bin/activate.fish
    if not test -f "$activate"
        echo "dg: missing activation script $activate" >&2
        return 1
    end
    if not source "$activate"
        echo "dg: failed to activate $activate" >&2
        return 1
    end
end

complete -c dg -f
complete -c dg -n __fish_is_first_arg -a '(_dg_completions)'
