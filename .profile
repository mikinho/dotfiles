# .profile

__add_to_path()
{
    while [ "$#" -gt 0 ]; do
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
if [ -x /usr/libexec/java_home ] && __java_home=$(/usr/libexec/java_home 2>/dev/null); then
    JAVA_HOME=$__java_home
    export JAVA_HOME
fi

unset __java_home

export EDITOR="${EDITOR:-vim}"
export VISUAL="${VISUAL:-$EDITOR}"

# ssh-add returns 1 for a reachable agent with no identities.
__agent_ready()
{
    [ -S "$1" ] || return 1
    SSH_AUTH_SOCK="$1" /usr/bin/ssh-add -l || [ "$?" -eq 1 ]
}

__start_local_agent()
{
    /usr/bin/lockf -t 2 9 || return 1

    # Another login may have started the agent while we waited.
    [ ! -L "$1" ] || return 1
    if [ -e "$1" ]; then
        # macOS Bash and zsh support the ownership test required here.
        # shellcheck disable=SC3067
        [ -S "$1" ] && [ -O "$1" ] || return 1
        __agent_ready "$1" && return 0
        /bin/unlink "$1" || return 1
    fi
    /usr/bin/ssh-agent -s -a "$1" -t 8h 9>&-
}

__login_agent()
{
    # Never adopt a forwarded socket from a different login.
    __agent_socket=$(/bin/launchctl getenv SSH_AUTH_SOCK) || __agent_socket=
    # SSH logins can lack the GUI session's launch environment. Query only
    # this user's OpenSSH service and verify the listener before using it.
    __agent_ready "$__agent_socket" && return 0
    [ -n "${SSH_CONNECTION:-}" ] || return 1
    __agent_socket=$(/bin/launchctl print "gui/$(/usr/bin/id -u)/com.openssh.ssh-agent" |
        /usr/bin/awk '/^[[:space:]]*path = .*\/Listeners$/ { sub(/^[[:space:]]*path = /, ""); print; exit }')
    __agent_ready "$__agent_socket"
}

__init_ssh_agent()
{
    # Only macOS Bash and zsh expose the platform flag used by this helper.
    # shellcheck disable=SC3028
    case ${OSTYPE:-} in darwin*) ;; *) return 0 ;; esac
    case $- in *i*) ;; *) [ -n "${SSH_CONNECTION:-}" ] || return 0 ;; esac
    __agent_ready "${SSH_AUTH_SOCK:-}" && return 0

    if ! __login_agent; then
        __agent_socket="$HOME/.ssh/local-agent.sock"
        # macOS Bash and zsh support the ownership test required here.
        # shellcheck disable=SC3067
        [ -d "$HOME/.ssh" ] && [ -O "$HOME/.ssh" ] && [ ! -L "$HOME/.ssh" ] || return 1
        [ ! -L "$__agent_socket" ] && [ ! -L "$__agent_socket.lock" ] || return 1
        if ! __agent_ready "$__agent_socket"; then
            (umask 077; __start_local_agent "$__agent_socket" 9>>"$__agent_socket.lock") || return 1
            __agent_ready "$__agent_socket" || return 1
        fi
    fi
    unset SSH_AGENT_PID
    export SSH_AUTH_SOCK="$__agent_socket"
}

__init_ssh_agent </dev/null >/dev/null 2>&1 || :
unset __agent_socket
unset -f __init_ssh_agent __login_agent __start_local_agent __agent_ready
unset -f __add_to_path

export PATH
