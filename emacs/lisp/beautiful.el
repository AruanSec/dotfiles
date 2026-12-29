;;; beautiful.el --- Clean UI and file explorer -*- lexical-binding: t; -*-
;; Requires Emacs 29+.
;;; Code:

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(unless package-archive-contents (package-refresh-contents))
(require 'use-package)
(setq use-package-always-ensure t)

;;; Frame and editing basics
(dolist (mode '(menu-bar-mode tool-bar-mode scroll-bar-mode))
  (when (fboundp mode) (funcall mode -1)))
(setq inhibit-startup-screen t
      ring-bell-function #'ignore
      use-dialog-box nil)
(add-to-list 'default-frame-alist '(internal-border-width . 16))
(set-frame-parameter nil 'internal-border-width 16)
(setq-default line-spacing 0.12)
(column-number-mode 1)
(global-hl-line-mode 1)
(global-auto-revert-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(pixel-scroll-precision-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)

;; First installed font wins
(when (display-graphic-p)
  (catch 'done
    (dolist (font '("JetBrains Mono" "Iosevka" "Cascadia Code" "Menlo" "DejaVu Sans Mono"))
      (when (find-font (font-spec :family font))
        (set-face-attribute 'default nil :family font :height 115)
        (throw 'done t)))))

;;; Theme, modeline, icons
(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t)
  (load-theme 'doom-tokyo-night t))

(use-package nerd-icons)

(use-package doom-modeline
  :init (doom-modeline-mode 1)
  :custom
  (doom-modeline-height 32)
  (doom-modeline-bar-width 4)
  (doom-modeline-buffer-encoding nil))

(use-package dashboard
  :custom
  (dashboard-banner-logo-title "Welcome back")
  (dashboard-startup-banner 'logo)
  (dashboard-center-content t)
  (dashboard-display-icons-p t)
  (dashboard-icon-type 'nerd-icons)
  (dashboard-set-file-icons t)
  (dashboard-set-heading-icons t)
  (dashboard-projects-backend 'project-el)
  (dashboard-items '((recents . 7) (projects . 5) (bookmarks . 5)))
  :config
  (dashboard-setup-startup-hook)
  (setq initial-buffer-choice (lambda () (get-buffer-create "*dashboard*"))))

;;; Sidebar file explorer (F8)
(use-package treemacs
  :bind (("<f8>" . treemacs)
         ("C-c f" . treemacs-find-file))
  :custom
  (treemacs-width 32)
  (treemacs-is-never-other-window nil)
  :config
  (treemacs-follow-mode 1)
  (treemacs-filewatch-mode 1))

(use-package treemacs-nerd-icons
  :after treemacs
  :config (treemacs-load-theme "nerd-icons"))

;;; Full-window file manager (C-x d)
(use-package dirvish
  :demand t
  :init
  (setq dired-dwim-target t
        dired-kill-when-opening-new-dired-buffer t)
  ;; BSD ls (macOS) lacks these flags
  (unless (eq system-type 'darwin)
    (setq dired-listing-switches "-alh --group-directories-first"))
  :custom
  (dirvish-attributes '(nerd-icons subtree-state vc-state git-msg file-size))
  :config
  (dirvish-override-dired-mode)
  :bind (("C-c d" . dirvish)
         :map dirvish-mode-map
         ("TAB" . dirvish-subtree-toggle)
         ("h" . dired-up-directory)
         ("l" . dired-find-file)))

;;; Minibuffer and discovery
(use-package vertico
  :init (vertico-mode 1))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package which-key
  :init (which-key-mode 1)
  :custom (which-key-idle-delay 0.5))

(provide 'beautiful)
;;; beautiful.el ends here
