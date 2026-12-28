# Set vt100 as terminal environment if none is set by the SSH client
if test -z $TERM; then
    TERM=vt100
fi
