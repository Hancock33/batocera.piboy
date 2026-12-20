# Set vt100 as terminal environment if none is set per SSH client
if test -z $TERM; then
    TERM=vt100
fi
