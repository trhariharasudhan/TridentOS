# Shown once per terminal: a reminder of the security check.
if [ -z "${TRIDENT_HINT_SHOWN:-}" ] && [ -t 1 ]; then
	export TRIDENT_HINT_SHOWN=1
	echo "TridentOS — run 'trident-check' to see your security status."
fi
