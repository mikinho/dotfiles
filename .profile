# .profile

function __add_to_path
{
    while (( "$#" )); do
        if [ -d "$1" ]; then
            case ":$PATH:" in
                *:"$1":*)
                    ;;
                *)
                    PATH="$1:$PATH"
                    ;;
            esac
        fi
        shift
    done
}

# Homebrew (Apple Silicon and Intel)
__add_to_path "/opt/homebrew/bin" "/opt/homebrew/sbin"
__add_to_path "$HOME/bin" "/usr/local/bin" "/usr/local/sbin"
__add_to_path "$HOME/.local/bin"
__add_to_path "$HOME/.luarocks/bin"

# Add JAVA_HOME
if [ -x /usr/libexec/java_home ] && /usr/libexec/java_home &>/dev/null; then
    JAVA_HOME=$(/usr/libexec/java_home)
    export JAVA_HOME
fi

# ssh-add returns 1 for a reachable agent with no identities.
function __agent_ready
{
    [[ -S "$1" ]] || return 1
    SSH_AUTH_SOCK="$1" /usr/bin/ssh-add -l || [[ $? == 1 ]]
}

function __start_local_agent
{
    local socket="$1"
    /usr/bin/lockf -t 2 9 || return 1

    # Another login may have started the agent while we waited.
    [[ ! -L "$socket" ]] || return 1
    if [[ -e "$socket" ]]; then
        [[ -S "$socket" && -O "$socket" ]] || return 1
        __agent_ready "$socket" && return 0
        /bin/unlink "$socket" || return 1
    fi
    /usr/bin/ssh-agent -s -a "$socket" -t 8h 9>&-
}

function __init_ssh_agent
{
    local socket
    [[ "$OSTYPE" == darwin* ]] || return 0
    [[ $- == *i* || -n "${SSH_CONNECTION:-}" ]] || return 0
    __agent_ready "${SSH_AUTH_SOCK:-}" && return 0

    # Never adopt a forwarded socket from a different login.
    socket=$(/bin/launchctl getenv SSH_AUTH_SOCK) || socket=
    if ! __agent_ready "$socket"; then
        socket="$HOME/.ssh/local-agent.sock"
        [[ -d "$HOME/.ssh" && -O "$HOME/.ssh" && ! -L "$HOME/.ssh" ]] || return 1
        [[ ! -L "$socket" && ! -L "$socket.lock" ]] || return 1
        if ! __agent_ready "$socket"; then
            (umask 077; __start_local_agent "$socket" 9>>"$socket.lock") || return 1
            __agent_ready "$socket" || return 1
        fi
    fi
    unset SSH_AGENT_PID
    export SSH_AUTH_SOCK="$socket"
}

__init_ssh_agent </dev/null >/dev/null 2>&1 || :
unset -f __init_ssh_agent __start_local_agent __agent_ready
unset -f __add_to_path

export PATH
