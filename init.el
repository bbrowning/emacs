;;; -*- lexical-binding: nil -*-
(add-to-list 'load-path "~/.emacs.d/vendor")
(require 'cl)

; custom place to save customizations
(setq custom-file "~/.emacs.d/config/custom.el")
;; These files are per-machine and gitignored, so there's no cookie to
;; share through the repo.  Emacs 31+ warns about loaded files with no
;; `lexical-binding' cookie; inhibit just that advisory while loading
;; them.  (Their scope is still the default dynamic binding.)
(let ((warning-inhibit-types '((files missing-lexbind-cookie))))
  (load custom-file)
  (when (file-exists-p "~/.emacs.d/.passwords") (load "~/.emacs.d/.passwords")))

(load "~/.emacs.d/config/global")
(load "~/.emacs.d/config/functions")
(load "~/.emacs.d/config/modes")

(vendor 'textile-mode)
(vendor 'color-theme)
(vendor 'vivid-chalk) 
(vendor 'yaml-mode)
(vendor 'rust-mode)

(load "~/.emacs.d/config/theme")
(load "~/.emacs.d/config/org")
(load "~/.emacs.d/config/javascript")
(load "~/.emacs.d/config/rust")

;; Marmalade package repo
(require 'package)
;; (add-to-list 'package-archives
;;              '("marmalade" . "http://marmalade-repo.org/packages/"))
(add-to-list 'package-archives
             '("melpa-stable" . "https://stable.melpa.org/packages/") t)
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; magit
(unless (package-installed-p 'magit)
  (package-refresh-contents)
  (package-install 'magit))


;; clojure-mode and paredit
(unless (package-installed-p 'clojure-mode)
  (package-refresh-contents)
  (package-install 'clojure-mode))
(unless (package-installed-p 'paredit)
  (package-refresh-contents)
  (package-install 'paredit))
(add-hook 'clojure-mode-hook 'paredit-mode)


;; go-mode
(unless (package-installed-p 'go-mode)
  (package-refresh-contents)
  (package-install 'go-mode))
;; (unless (package-installed-p 'go-autocomplete)
;;   (package-refresh-contents)
;;   (package-install 'go-autocomplete))
(load "~/.emacs.d/config/golang")

;; flycheck
(unless (package-installed-p 'flycheck)
  (package-refresh-contents)
  (package-install 'flycheck))
(global-flycheck-mode)

;; workaround for outdated go support in flycheck
;; remove once https://github.com/flycheck/flycheck/pull/1525 released to stable
(let ((govet (flycheck-checker-get 'go-vet 'command)))
  (when (equal (cadr govet) "tool")
    (setf (cdr govet) (cddr govet))))

;; markdown-mode
(unless (package-installed-p 'markdown-mode)
  (package-refresh-contents)
  (package-install 'markdown-mode))
(setq markdown-command '("pandoc" "--from=gfm" "--to=html5"))


;; csharp-mode
(unless (package-installed-p 'csharp-mode)
  (package-refresh-contents)
  (package-install 'csharp-mode))


;; ugh electric indents
;(electric-indent-mode -1) ; globally
;; or
(add-hook 'org-mode-hook (lambda () (electric-indent-local-mode -1)))


;; Zero-dependency Apple container TRAMP method
(with-eval-after-load 'tramp
  (add-to-list 'tramp-methods
               '("container"
                 (tramp-login-program "container")
                 (tramp-login-args (("exec") ("-i") ("-u" "%u") ("%h") ("/bin/sh")))
                 (tramp-remote-shell "/bin/sh")
                 (tramp-remote-shell-args ("-i" "-c")))))
;; (Alternatively, install `apple-container-tramp` from MELPA.)
;; Security guardrails for viewing agent-generated files with tramp
(setq enable-local-eval nil
      enable-remote-dir-locals nil
      org-confirm-babel-evaluate t)
