;;; init.el --- Emacs configuration file -*- lexical-binding: t; -*-
;;*****************************************************************************
;; Title: emacs
;; Description: emacs configuration file
;; Author: Sebastian Sonntag
;; Date: 2026-02-11
;; License: MIT
;;*****************************************************************************

;;; Commentary:
;; Translated from vimrc using Evil mode for Vim keybindings and
;; modern built-in/MELPA packages.

;;; Code:

;; ------------------------------------------------------------
;; 1. Core / Bootstrap & Package Management
;; ------------------------------------------------------------

(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("gnu"   . "https://elpa.gnu.org/packages/")))
(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

;; use-package ist seit Emacs 29 built-in
(unless (package-installed-p 'use-package)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)

;; Performance tuning (entspricht hidden, updatetime, timeoutlen, etc.)
(setq gc-cons-threshold (* 50 1000 1000)) ; Schnellerer Start
(setq read-process-output-max (* 1024 1024)) ; Bessere LSP-Performance
(setq idle-update-delay 0.3)              ; Entspricht updatetime=300
(setq use-short-answers t)                ; y/n statt yes/no

;; ------------------------------------------------------------
;; 2. Evil Mode (Vim-Emulation & Leader Key)
;; ------------------------------------------------------------

(use-package evil
  :init
  (setq evil-want-integration t
        evil-want-keybinding nil
        evil-want-C-u-scroll t
        evil-undo-system 'undo-redo) ; Natives Undo-System (Emacs 28+)
  :config
  (evil-mode 1))

;; Vim-Bindings in anderen Modi (Magit, Treemacs, etc.)
(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

;; 'kj' zum Verlassen des Insert-Modes (inoremap kj <Esc>)
(use-package evil-escape
  :after evil
  :config
  (setq-default evil-escape-key-sequence "kj")
  (setq-default evil-escape-delay 0.2)
  (evil-escape-mode 1))

;; Leader Key (Space) & Keymaps verwalten
(use-package general
  :config
  (general-create-definer my/leader-keys
    :keymaps '(normal insert visual emacs)
    :prefix "SPC"
    :global-prefix "C-SPC"))

;; Entspricht timeoutlen / zeigt verfügbare Leader-Tasten an
(use-package which-key
  :init
  (setq which-key-idle-delay 0.5)
  :config
  (which-key-mode 1))

;; ------------------------------------------------------------
;; 3. Colorscheme & Statusline (onedark + lightline)
;; ------------------------------------------------------------

(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t) ; onedark_terminal_italics = 1
  ;; Entspricht onedark 'darker'
  (load-theme 'doom-one t)
  (doom-themes-visual-bell-config))

;; Statusline (Pendant zu lightline.vim)
(use-package doom-modeline
  :init (doom-modeline-mode 1)
  :config
  (setq doom-modeline-height 25
        doom-modeline-buffer-file-name-style 'relative-from-project))

;; ------------------------------------------------------------
;; 4. UI Settings
;; ------------------------------------------------------------

;; Minimale UI (kein Toolbar/Scrollbar/Menubar – sicher für Terminal & GUI)
(when (fboundp 'menu-bar-mode)   (menu-bar-mode -1))
(when (fboundp 'tool-bar-mode)   (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

;; Zeilennummern (set number & set relativenumber)
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)

;; Cursorline & Scrolloff
(global-hl-line-mode 1)
(setq scroll-margin 5)

;; Splits (splitbelow & splitright)
(setq split-height-threshold nil)
(setq split-width-threshold 0)

;; Spaltenmarkierung bei Spalte 81 (colorcolumn=81)
(setq-default fill-column 80)
(global-display-fill-column-indicator-mode 1)

;; Kein Zeilenumbruch (set nowrap)
(setq-default truncate-lines t)

;; Ruler (Zeile & Spalte in Modeline)
(column-number-mode 1)

;; ------------------------------------------------------------
;; 5. Editing Behavior & Indentation
;; ------------------------------------------------------------

(setq-default indent-tabs-mode nil) ; set expandtab
(setq-default tab-width 4)          ; set tabstop=4 / shiftwidth=4

;; Dateityp-spezifische Einrückungen
(add-hook 'python-mode-hook (lambda () (setq tab-width 4 python-indent-offset 4)))
(dolist (hook '(c-mode-hook c++-mode-hook html-mode-hook nxml-mode-hook
                markdown-mode-hook latex-mode-hook ruby-mode-hook emacs-lisp-mode-hook))
  (add-hook hook (lambda ()
                   (setq tab-width 2)
                   (setq-local c-basic-offset 2)
                   (setq-local ruby-indent-level 2)
                   (setq-local lisp-body-indent 2))))

;; ------------------------------------------------------------
;; 6. Search Behavior
;; ------------------------------------------------------------

;; ignorecase & smartcase
(setq case-fold-search t)
(setq search-highlight t)
(setq isearch-lazy-highlight t)

;; ------------------------------------------------------------
;; 7. Clipboard
;; ------------------------------------------------------------

;; set clipboard=unnamedplus
(setq select-enable-clipboard t
      select-enable-primary t)

;; ------------------------------------------------------------
;; 8. Backup / Auto-Save / Persistent Undo
;; ------------------------------------------------------------

;; Verzeichnisse anlegen, falls nicht vorhanden
(dolist (dir '("~/.emacs.d/backup" "~/.emacs.d/auto-save" "~/.emacs.d/undo"))
  (unless (file-exists-p dir)
    (make-directory dir t)))

(setq backup-directory-alist '(("." . "~/.emacs.d/backup")))
(setq auto-save-file-name-transforms '((".*" "~/.emacs.d/auto-save/" t)))
(setq make-backup-files t)

;; Persistent Undo (entspricht undofile / undodir)
(use-package undo-fu-session
  :config
  (setq undo-fu-session-directory "~/.emacs.d/undo")
  (global-undo-fu-session-mode 1))

;; ------------------------------------------------------------
;; 9. Plugin-Pendants (Navigation, Git, Comments, LSP, Linting)
;; ------------------------------------------------------------

;; File Navigation: fzf -> Vertico + Consult
(use-package vertico
  :init (vertico-mode 1))

(use-package orderless
  :init
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package consult)

;; NERDTree -> Treemacs
(use-package treemacs
  :defer t
  :config
  (setq treemacs-width 30))

(use-package treemacs-evil
  :after (treemacs evil))

;; Git: vim-fugitive -> Magit
(use-package magit
  :commands magit-status)

;; Git Gutter: vim-signify -> diff-hl
(use-package diff-hl
  :config
  (global-diff-hl-mode 1)
  (add-hook 'magit-pre-refresh-hook 'diff-hl-magit-pre-refresh)
  (add-hook 'magit-post-refresh-hook 'diff-hl-magit-post-refresh))

;; Comment toggling: vim-commentary -> evil-commentary
(use-package evil-commentary
  :after evil
  :config
  (evil-commentary-mode 1))

;; Native LSP: vim-lsp -> Eglot (built-in ab Emacs 29)
(use-package eglot
  :ensure nil
  :hook ((python-mode c-mode c++-mode ruby-mode) . eglot-ensure)
  :config
  (setq eglot-autoshutdown t))

;; Linting: ALE -> Flymake (built-in, harmoniert direkt mit Eglot)
(add-hook 'prog-mode-hook #'flymake-mode)

;; ------------------------------------------------------------
;; 10. Autocommands
;; ------------------------------------------------------------

;; Trailing whitespace beim Speichern entfernen
(add-hook 'before-save-hook #'delete-trailing-whitespace)

;; Letzte Cursor-Position wiederherstellen
(save-place-mode 1)

;; ------------------------------------------------------------
;; 11. Keymaps (mit Space als Leader)
;; ------------------------------------------------------------

(my/leader-keys
  ;; Basic
  "w"  '(save-buffer :which-key "Save file")
  "q"  '(evil-quit :which-key "Quit window")
  "x"  '(evil-save-and-close :which-key "Save & Quit")

  ;; File Navigation
  "n"  '(treemacs :which-key "Toggle Treemacs")
  "ff" '(find-file :which-key "Find file")
  "fg" '(consult-git-grep :which-key "Git grep / files")

  ;; Search highlight löschen
  "/"  '(evil-ex-nohighlight :which-key "Clear search highlight")

  ;; Buffer Navigation
  "bn" '(next-buffer :which-key "Next buffer")
  "bp" '(previous-buffer :which-key "Previous buffer")
  "bd" '(kill-current-buffer :which-key "Delete buffer")

  ;; LSP (Eglot)
  "gd" '(xref-find-definitions :which-key "Go to definition")
  "gr" '(xref-find-references :which-key "Find references")
  "rn" '(eglot-rename :which-key "Rename symbol")
  "ca" '(eglot-code-actions :which-key "Code action")

  ;; Git (Bonus für Magit)
  "gs" '(magit-status :which-key "Git status"))

;;; init.el ends here
