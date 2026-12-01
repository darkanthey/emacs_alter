;;; .emacs --- My emacs chat config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(use-package alert
  :defer
  ;; macOS: Notification Center via osascript, no extra tools needed.
  ;; Linux: desktop notifications via notify-send (libnotify).
  :custom (alert-default-style (if (eq system-type 'darwin) 'osx-notifier 'libnotify)))


(use-package telega
  :bind ("C-c m" . telega)
  :defer
  :custom
  (telega-alert-mode 1)
  (telega-adblock-mode 1)
  (global-telega-url-shorten-mode 1)
  (telega-temp-dir "/tmp/telega")
  (telega-user-use-avatars 1)
  (telega-server-logfile nil)
  (telega-chat-use-markdown-formatting 1)
  (telega-emoji-use-images 1)
  (telega-msg-rainbow-title 1)
  (telega-autoplay-mode 1)
  (telega-chat-fill-column 80)
  ;; TDLib built from source into ~/.local/tdlib (see README), no sudo.
  (telega-server-libs-prefix (expand-file-name "~/.local/tdlib")))


;;; 60_chat.el ends here
