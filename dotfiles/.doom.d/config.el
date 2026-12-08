;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets.
(setq user-full-name "Lucas Ford"
      user-mail-address "lcford2@ncsu.edu")

;; Doom exposes five (optional) variables for controlling fonts in Doom. Here
;; are the three important ones:
;;
;; + `doom-font'
;; + `doom-variable-pitch-font'
;; + `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;;
;; They all accept either a font-spec, font string ("Input Mono-12"), or xlfd
;; font string. You generally only need these two:
 (setq doom-font (font-spec :family "DejaVuSansM Nerd Font" :size 16 :weight 'semi-light)
       doom-variable-pitch-font (font-spec :family "DejaVuSansM Nerd Font" :size 16))

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)
;; (setq doom-theme 'doom-monokai-classic)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; 79-column indicator (built-in, replaces the old `column-marker' package)
(setq-default fill-column 79)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

(beacon-mode 1)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/Documents/org/")

;; This allows org to find files in subdirectories of `org-directory`
(unless (file-directory-p org-directory)
  (make-directory org-directory t))
(setq org-agenda-files (directory-files-recursively org-directory "\\.org$"))

;; This allows org to find files in subdirectories of `org-directory`
;; when exporting org stuff I want it to go to specific export directorys (e.g., export_tex, export_md)
;; this keeps my org directories from being cluttered
(defvar org-export-output-directory-prefix "export_" "prefix of directory used for org-mode export")

(defadvice org-export-output-file-name (before org-add-export-dir activate)
"Modifies org-export to place exported files in a different directory"
(when (not pub-dir)
        (setq pub-dir (concat org-export-output-directory-prefix (substring extension 1)))
        (when (not (file-directory-p pub-dir))
        (make-directory pub-dir))))

;; pretty org headings/tables (replaces the unmaintained `org-bullets')
(use-package! org-modern
  :hook (org-mode . org-modern-mode)
  :hook (org-agenda-finalize . org-modern-agenda))

;; persist org clock over sessions
(setq org-clock-persist 'history)
(org-clock-persistence-insinuate)

(use-package org-auto-tangle
  :defer t
  :hook (org-mode . org-auto-tangle-mode))

(setq org-agenda-show-future-repeats 'next)

(use-package org-tempo)

(setq vterm-shell "/bin/zsh")

;; Use the pure-Elisp `eat' backend instead of the default `vterm' one:
;; vterm's native module isn't compiled on this machine (needs the
;; libvterm-devel system package, which requires sudo to install).
(setq claude-code-ide-terminal-backend 'eat)

(use-package! claude-code-ide
  :bind ("C-c C-'" . claude-code-ide-menu)
  :config
  (claude-code-ide-emacs-tools-setup))

(global-set-key (kbd "C-/") 'comment-line)

(global-set-key (kbd "M->") 'evil-window-increase-width)
(global-set-key (kbd "M-<") 'evil-window-decrease-width)

(yas-global-mode 1)
(setq yas-snippet-dirs
      '("~/.doom.d/snippets"))
