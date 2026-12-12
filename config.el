(add-to-list 'exec-path (expand-file-name "~/.cargo/bin"))
(add-to-list 'exec-path (expand-file-name "~/.local/bin"))
(add-to-list 'exec-path (expand-file-name "~/.local/share/cargo/bin"))
(add-to-list 'exec-path (expand-file-name "/home/boris/.config/doom/helpers/.venv/bin"))
(add-to-list 'exec-path
             (expand-file-name "~/.config/doom/helpers/node_modules/.bin"))
(add-to-list 'exec-path "/usr/local/bin")

(setq doom-font (font-spec :family "JetBrainsMono Nerd Font Mono" :size 22)
      doom-variable-pitch-font (font-spec :family "JetBrainsMono Nerd Font" :size 22)
      doom-big-font (font-spec :family "JetBrainsMono Nerd Font Mono" :size 26)
      doom-symbol-font (font-spec :family "JetBrainsMono Nerd Font Mono"))
(setq doom-theme 'doom-gruvbox)
(setq display-line-numbers-type 'relative)
(require 'server)
(unless (server-running-p)
  (server-start))
(require 'org-protocol)
(require 'org-roam-protocol)
;; Make _ and - word constituents in every buffer.
(defun my/set-word-chars ()
  "Make _ and - word constituents in the current buffer."
  (modify-syntax-entry ?_ "w")
  (modify-syntax-entry ?- "w"))

(add-hook 'after-change-major-mode-hook #'my/set-word-chars)


(setq ispell-alternate-dictionary "~/.local/share/dict/all.words")

(setq apheleia-log-debug-info t)

(load! "local/+orgdir")
(load! "+keymap")
(load! "+latex")

(after! ispell
  (setq ispell-program-name "hunspell")
  ;; Configure your dictionaries (e.g., US English and French)
  (setq ispell-dictionary "en_US,ru_RU")

  ;; Advise ispell-hunspell-add-multi-dice to correctly parse the comma-separated list
  (ispell-set-spellchecker-params)
  (ispell-hunspell-add-multi-dic "en_US,ru_RU"))


(set-file-template! "/Makefile$"
  :trigger "__makefile-cpp"
  :mode 'makefile-gmake-mode)

(after! apheleia
  (set-formatter! 'mbake
    '("bash" "-c" "mbake format \"$0\" && cat \"$0\"" input)
    :modes '(makefile-gmake-mode makefile-bsdmake-mode makefile-mode))
  (set-formatter! 'python-json '("python3" "-m" "json.tool") :modes '(json-mode json-ts-mode))
  (setf (alist-get 'json-mode apheleia-mode-alist) 'python-json)
  (setf (alist-get 'json-ts-mode apheleia-mode-alist) 'python-json)
  (setf (alist-get 'prettier-markdown apheleia-formatters)
        '("prettier" "--parser" "markdown"
          "--stdin-filepath" filepath))

  (setf (alist-get 'markdown-mode apheleia-mode-alist)
        'prettier-markdown)

  (setf (alist-get 'gfm-mode apheleia-mode-alist)
        'prettier-markdown)
  )

(defun my/cpp-compile-and-run ()
  "Compile the current C++ file with g++ and run it in a comint buffer."
  (interactive)
  (let* ((src (buffer-file-name))
         (exe (file-name-sans-extension src))
         (default-directory (file-name-directory src)))
    (unless (string-match-p "\\.\\(cpp\\|cc\\|cxx\\|C\\)\\'" src)
      (user-error "Not a C++ file"))
    (compile (format "g++ -std=c++17 -Wall -Wextra -O2 -o %s %s && echo \"-------------------------- OUTPUT --------------------------\" && %s"
                     (shell-quote-argument exe)
                     (shell-quote-argument src)
                     (shell-quote-argument exe)))))

(map! :map (c++-mode-map c-mode-map)
      :localleader
      :desc "Compile & run C++" "r" #'my/cpp-compile-and-run)

(defun my/eglot-capf ()
  (setq-local completion-at-point-functions
              (list (cape-capf-super
                     #'eglot-completion-at-point
                     #'yasnippet-capf
                     #'cape-file))))

(add-hook 'eglot-managed-mode-hook #'my/eglot-capf)
(after! eglot
  (add-to-list 'eglot-server-programs
               '(python-mode . ("pyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '(python-ts-mode . ("pyright-langserver" "--stdio"))))

(setq my/rawg-api-key "4e394795884c4968bb06288ad423a2fd")
(setq orgmdb-omdb-apikey "cf06fc05")
(setq orgmdb-poster-folder nil)

(load! "+org")
(load! "+addmedia")
(load! "+mediadb")
(load! "+markdown")

(after! hl-todo
  (setq hl-todo-keyword-faces
        '(("TODO"   . (:background "#e5c07b" :foreground "#282c34" :weight bold))
          ("NOTE"   . (:background "#98c379" :foreground "#282c34" :weight bold)) ; Зеленый фон
          ("FIXME"  . (:background "#e06c75" :foreground "#282c34" :weight bold))
          ("HACK"   . (:background "#c678dd" :foreground "#282c34" :weight bold))
          ("REVIEW" . (:background "#56b6c2" :foreground "#282c34" :weight bold)))))

(use-package! rainbow-mode
  :hook ((emacs-lisp-mode   . rainbow-mode)))
(defun my/markdown-to-org ()
  "Convert current Markdown file to Org format using Pandoc."
  (interactive)
  (let ((md-file (buffer-file-name)))
    (unless md-file
      (user-error "Buffer is not visiting a file"))
    (let* ((org-file (concat (file-name-sans-extension md-file) ".org"))
           (status
            (process-file
             "pandoc" nil "*pandoc*" nil
             "-f" "markdown+tex_math_dollars+tex_math_single_backslash"
             "-t" "org"
             "-o" org-file
             md-file)))
      (if (and (integerp status) (zerop status))
          (progn
            (find-file org-file)
            (message "Converted to %s" org-file))
        (display-buffer "*pandoc*")
        (user-error "Pandoc failed (status %s); see *pandoc* buffer" status)))))

(use-package! csv-mode
  :mode "\\.csv\\'"
  :init
  (setq csv-align-style 'left
        csv-align-padding 3)
  :config
  (add-hook 'csv-mode-hook
            (lambda ()
              (setq-local truncate-lines t)
              (csv-align-mode 1))))

(defun my/doom-sync-fix-stdin (args)
  (if (equal (car args) "bin/doom sync -B -e")
      (cons (concat (car args) " </dev/null")
            (cdr args))
    args))

(advice-add 'compilation-start :filter-args
            #'my/doom-sync-fix-stdin)
