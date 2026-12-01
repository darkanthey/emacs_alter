#!/bin/sh
# macOS app bundle if present, otherwise `emacs` from PATH (Linux).
MYEMACSPATH=""
[ -x /Applications/Emacs.app/Contents/MacOS/Emacs ] && MYEMACSPATH="/Applications/Emacs.app/Contents/MacOS/"
[ -z "$MYEMACSCLIENT" ] && MYEMACSCLIENT="emacs"
# emacsclient won't work in git mergetool
# $1=$LOCAL $2=$REMOTE $3=$BASE $4=$MERGED
if [ "$MYEMACSCLIENT" = "emacs" ]; then
  $MYEMACSPATH$MYEMACSCLIENT -nw -Q --eval "(setq startup-now t)" -l "$HOME/.config/emacs_alter/merge_init.el" --eval "(progn (setq ediff-quit-hook 'kill-emacs) (if (file-readable-p
\"$3\") (ediff-merge-files-with-ancestor \"$1\" \"$2\" \"$3\" nil \"$4\") (ediff-merge-files \"$1\" \"$2\" nil \"$4\")))"
else
  $MYEMACSPATH$MYEMACSCLIENT -nw --eval "(progn (setq ediff-quit-hook 'kill-emacs) (if (file-readable-p \"$3\") (ediff-merge-files-with-ancestor \"$1\" \"$2\" \"$3\"
nil \"$4\") (ediff-merge-files \"$1\" \"$2\" nil \"$4\")))"
fi
