# Specify default editor. Possible values: vim, nano, ed etc.
export EDITOR=subl
export VISUAL=subl

# Specify my language environment, you can check your configs with `locale`
export LANG=en_CA.UTF-8
export LC_ALL=en_CA.UTF-8

# Opt-out of Homebrew's analytics
export HOMEBREW_NO_ANALYTICS=1

# Prevent Homebrew from following redirects from HTTPS to HTTP
export HOMEBREW_NO_INSECURE_REDIRECT=1

# export PATH="/usr/local/opt/ruby/bin:$PATH"

# Connect libpq
_libpq_bin="${HOMEBREW_PREFIX:-/usr/local}/opt/libpq/bin"
[[ -d "$_libpq_bin" ]] && export PATH="$_libpq_bin:$PATH"
unset _libpq_bin