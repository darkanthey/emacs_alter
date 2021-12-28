;;; .emacs --- My emacs chat config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(use-package telega
  :commands telega
  :hook ((telega-root-mode . telega-notifications-mode)
         (telega-load-hook . global-telega-url-shorten-mode))
  :config
  (setq telega-notifications-mode t
	telega-temp-dir "/tmp/telega"
        telega-user-use-avatars nil
        telega-server-logfile nil
        telega-chat-use-markdown-formatting t
        telega-emoji-use-images t
        telega-completing-read-function #'ivy-completing-read
        telega-msg-rainbow-title nil
        telega-chat-fill-column 80))


(use-package alert
  :commands alert
  :init (setq alert-default-style 'notifier))


(use-package gnus
  :commands gnus
  :config
  (setq nnml-directory "~/Templates/Mail")
  (setq message-directory "~/Templates/Mail")
  (setq gnus-asynchronous t)

  ;; ask encyption password once
  (setq epa-file-cache-passphrase-for-symmetric-encryption t)

  (setq gnus-select-method '(nnnil ""))
  (add-to-list 'gnus-secondary-select-methods
               '(nnimap "gmail"
                        (nnimap-address "imap.gmail.com")
                        (nnimap-server-port 993)
                        (nnimap-stream ssl)
                        (nnir-search-engine imap)
                        (nnimap-expunge-on-close always)
                        (gnus-check-new-newsgroups nil)
                        ; @see http://www.gnu.org/software/emacs/manual/html_node/gnus/Expiring-Mail.html
                        ;; press 'E' to expire email
                        (nnmail-expiry-target "nnimap+gmail:[Gmail]/Bin")
                        (nnmail-expiry-wait 90)))
  ;; (add-to-list 'gnus-secondary-select-methods
  ;;              '(nnimap "company"
  ;;                       (nnimap-address "imap.gmail.com")
  ;;                       (nnimap-server-port 993)
  ;;                       (nnimap-stream ssl)
  ;;                       (nnir-search-engine imap)
  ;;                       (nnimap-expunge-on-close always)
  ;;                       (gnus-check-new-newsgroups nil)
  ;;                       (nnmail-expiry-target "nnimap+gmail:[Gmail]/Bin")
  ;;                       (nnmail-expiry-wait 90)))


  (setq gnus-thread-sort-functions
        '((not gnus-thread-sort-by-date)
          (not gnus-thread-sort-by-number))))


(use-package notmuch
  :commands notmuch-hello
  :bind (("C-c m" . notmuch-hello))
  :config
  (progn
    (unless (or (file-exists-p "~/Sites/mail/.notmuch")
                (file-exists-p "~/Maildir/.notmuch"))
      (setq notmuch-command "notmuch-spigot"))
    (setq notmuch-search-oldest-first t
          notmuch-hello-hide-tags '(".bf_spam" ".bf_ham")
          notmuch-hello-thousands-separator "."
          notmuch-saved-search-sort-function 'notmuch-sort-saved-searches
          notmuch-archive-tags '("-inbox" "-unread"))
    (setq notmuch-search-line-faces
          '(("unread" . notmuch-search-unread-face)
            ("flagged" . notmuch-search-flagged-face)
            ("pagerduty" :foreground "green" :background "red")
            ("concur" :foreground "green" :background "red")
            ("alerts" :background "grey30")
            ("cron" :background "grey30")
            ("review" :background "#2B2900")
            ("ticket" :background "#260026")
            ("dogfood" :background "#012000")
            ("lists/transtaskforce" :background "#090033")
            ))))


;;; 60_chat.el ends here
