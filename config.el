;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;;;; User Information
(setq user-full-name "Jeremy Shi"
      user-mail-address "jeremyshijj@proton.me")

;;;; Environment Setup
;; Force POSIX shell for compatibility
(setq shell-file-name (executable-find "bash"))

;;;; Appearance
(setq doom-theme 'gruvbox-dark-soft)

(setq doom-font (font-spec :family "Aporetic Serif Mono" :size 16)
      doom-variable-pitch-font (font-spec :family "Aporetic Sans" :size 16))

(after! doom-modeline
  (setq doom-modeline-major-mode-icon t
        doom-modeline-buffer-encoding t
        doom-modeline-indent-info t
        doom-modeline-height 25
        doom-modeline-time-icon nil
        doom-modeline-bar-width 4
        doom-modeline-window-width-limit nil)
  (custom-set-faces
   '(mode-line-active ((t (:family "Aporetic Serif" :height 1.0))))
   '(mode-line-inactive ((t (:family "Aporetic Serif" :height 1.0))))))

(setq fancy-splash-image (concat doom-user-dir "blackhole-lines.svg"))
(setq doom-themes-treemacs-theme "doom-colors")

;;;; Core Editor
(setq display-line-numbers-type t)

(setq display-time-format "%k:%M %D"
      display-time-default-load-average nil)
(display-time-mode t)

;; Case-insensitive completion everywhere
(setq read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t
      completion-ignore-case t)

(setq-default tab-width 2
              c-default-style "gnu")

;; Evil in minibuffer (e.g. for ex commands)
(setq evil-want-minibuffer t)
;; Emacs 31 reuses minibuffers and kills their buffer-local variables on
;; re-entry, wiping the `insert' default that `evil-local-mode' sets for
;; minibuffers -- so every minibuffer after the first opened in normal state.
;; https://github.com/emacs-evil/evil/issues/2034 (still open, 2026-09)
(put 'evil-default-state 'permanent-local t)
(put 'evil-echo-state 'permanent-local t)
;; SVG backend for sharper PDF rendering
(setq doc-view-mupdf-use-svg t)
(setq treemacs-git-mode 'deferred)

;; Reuse current workspace for new emacsclient frames
(after! persp-mode
  (setq persp-emacsclient-init-frame-behaviour-override
        `(+workspace-current-name)))

;;;; Org Mode
(setq org-directory "~/org/")

(add-hook! 'org-mode-hook
           #'variable-pitch-mode
           #'visual-line-mode
           #'org-fragtog-mode)

(after! org
  (setq org-preview-latex-default-process 'dvisvgm
        org-startup-with-latex-preview t)

  ;; Agenda sources
  (setq org-agenda-files (list org-directory))

  ;; TODO workflow
  (setq org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@)" "|" "DONE(d!)" "KILL(k@)")
          (sequence "APPLY(a)" "APPLIED(A)" "INTERVIEW(i)" "OFFER(o)" "|" "ACCEPT(c)" "REJECT(r)")))

  (setq org-todo-keyword-faces
        '(("NEXT"      . (:foreground "#fabd2f" :weight bold))
          ("WAIT"      . (:foreground "#83a598" :weight bold))
          ("KILL"      . (:foreground "#928374" :weight bold))
          ("APPLY"     . (:foreground "#d3869b" :weight bold))
          ("APPLIED"   . (:foreground "#fe8019" :weight bold))
          ("INTERVIEW" . (:foreground "#fabd2f" :weight bold))
          ("OFFER"     . (:foreground "#b8bb26" :weight bold))
          ("REJECT"    . (:foreground "#928374" :weight bold))))

  ;; Log DONE timestamps
  (setq org-log-done 'time
        org-log-into-drawer t)

  ;; Statistics cookies count nested checkboxes recursively
  (setq org-checkbox-hierarchical-statistics nil)

  ;; Tags
  (setq org-tag-alist
        '((:startgroup) ("@school" . ?s) ("@job" . ?j) ("@personal" . ?p) (:endgroup)
          ("deadline" . ?d) ("errand" . ?e) ("phone" . ?h) ("email" . ?m)))

  ;; Refile into any file heading (up to 3 levels deep)
  (setq org-refile-targets '((org-agenda-files :maxlevel . 3))
        org-refile-use-outline-path 'file
        org-outline-path-complete-in-steps nil)

  ;; School capture: prompts to pick a top-level heading from school.org
  (defun my/org-capture-school-class ()
    "Move point to end of a user-chosen top-level heading in school.org."
    (let ((buf (org-capture-target-buffer "school.org")))
      (set-buffer buf)
      (goto-char (point-min))
      (let (headings)
        (while (re-search-forward "^\\* \\(.+\\)" nil t)
          (push (match-string-no-properties 1) headings))
        (setq headings (nreverse headings))
        (let ((choice (completing-read "Class: " headings nil t)))
          (goto-char (point-min))
          (re-search-forward (format "^\\* %s" (regexp-quote choice)))
          (org-end-of-subtree t)))))

  ;; Capture templates
  (setq org-capture-templates
        '(("s" "School task" entry (function my/org-capture-school-class)
           "* TODO %?\nDEADLINE: %^{Deadline}t" :empty-lines 0)
          ("p" "Personal" entry (file+headline "personal.org" "Tasks")
           "* TODO %?\n" :empty-lines 0)
          ("j" "Job Application" entry (file+headline "jobs.org" "Applications")
           "* APPLY %? :@job:\n:PROPERTIES:\n:COMPANY:  \n:ROLE:     \n:URL:      \n:APPLIED:  %U\n:END:\n" :empty-lines 0)
          ("n" "Note" entry (file "inbox.org")
           "* %?\n%U\n" :empty-lines 0)))

  ;; Agenda views
  (setq org-agenda-custom-commands
        '(("d" "Dashboard"
           ((agenda "" ((org-agenda-span 7)
                        (org-deadline-warning-days 7)))
            (todo "NEXT" ((org-agenda-overriding-header "Up Next")))
            (todo "WAIT" ((org-agenda-overriding-header "Waiting On")))
            (todo "APPLIED" ((org-agenda-overriding-header "Pending Applications")))))
          ("j" "Job Search"
           ((todo "APPLY" ((org-agenda-overriding-header "To Apply")))
            (todo "APPLIED" ((org-agenda-overriding-header "Applied")))
            (todo "INTERVIEW" ((org-agenda-overriding-header "Interviews")))
            (todo "OFFER" ((org-agenda-overriding-header "Offers"))))))))

;; Fixed-pitch faces for code/tables in variable-pitch org buffers
(custom-theme-set-faces
 'user
 '(org-block ((t (:inherit fixed-pitch))))
 '(org-code ((t (:inherit (shadow fixed-pitch)))))
 '(org-document-info ((t (:foreground "dark orange"))))
 '(org-document-info-keyword ((t (:inherit (shadow fixed-pitch)))))
 '(org-indent ((t (:inherit (org-hide fixed-pitch)))))
 '(org-link ((t (:foreground "royal blue" :underline t))))
 '(org-meta-line ((t (:inherit (font-lock-comment-face fixed-pitch)))))
 '(org-property-value ((t (:inherit fixed-pitch))) t)
 '(org-special-keyword ((t (:inherit (font-lock-comment-face fixed-pitch)))))
 '(org-table ((t (:inherit fixed-pitch :foreground "#83a598"))))
 '(org-tag ((t (:inherit (shadow fixed-pitch) :weight bold :height 0.8))))
 '(org-tag-group ((t (:inherit (shadow fixed-pitch) :weight bold :height 0.8))))
 '(org-verbatim ((t (:inherit (shadow fixed-pitch)))))
 '(org-block-begin-line ((t (:inherit (shadow fixed-pitch)))))
 '(org-block-end-line ((t (:inherit (shadow fixed-pitch))))))

;; Syntax-highlighted LaTeX export via engrave-faces
(use-package! engrave-faces-latex
  :after ox-latex)
(setq org-latex-src-block-backend 'engraved
      org-latex-engraved-theme 'modus-operandi)

;;;; Languages

;; Auto-fill in text modes (except org, which uses visual-line-mode)
(add-hook! 'text-mode-hook
  (lambda ()
    (unless (derived-mode-p 'org-mode)
      (auto-fill-mode t))))

;;; Python — use yapf instead of LSP formatter
;; Set `+format-with' rather than toggling `+format-with-lsp-mode': Doom turns
;; that mode back on when the language server starts unless `+format-with' is
;; set. python-base-mode-hook covers python-ts-mode (+tree-sitter) as well.
(setq-hook! 'python-base-mode-hook +format-with 'yapf)
(with-eval-after-load 'python
  (setq-default python-indent-offset 2)
  (set-formatter! 'yapf '("yapf"
                          "--style={based_on_style: pep8, indent_width: 2}")
    :modes '(python-mode python-ts-mode)))

;;; Java — manual jdtls client registration
(after! lsp-mode
  (add-to-list 'lsp-language-id-configuration '(java-mode . "java"))
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection "jdtls")
                    :activation-fn (lsp-activate-on "java")
                    :server-id 'jdtls)))

;;;; LSP
;; Doom's :tools lsp already builds lsp-mode with plists and raises
;; `read-process-output-max' while a server runs.
(setq lsp-headerline-breadcrumb-enable t)

;;;; GPTel — Gemini backend with auth-source API key
(after! gptel
  (setq
   gptel-model 'gemini-flash-latest
   gptel-backend (gptel-make-gemini "Gemini"
                   :key (lambda ()
                          (require 'auth-source)
                          (let ((secret (plist-get (car (auth-source-search :host "generativelanguage.googleapis.com" :user "apikey" :max 1)) :secret)))
                            (if (functionp secret) (funcall secret) secret)))
                   :stream t)
   gptel-default-mode 'org-mode
   gptel-include-reasoning nil))

;;;; agent-shell — Claude Code and Codex over ACP
;; The adapters come from the AUR (claude-agent-acp, codex-acp). They read the
;; usual ~/.claude and ~/.codex config, so logins, settings and hooks carry over.
(use-package! agent-shell
  :defer t
  :init
  (map! :leader :desc "Agent shell" "o c" #'agent-shell)
  :config
  ;; Offer only the agents I use when starting a shell.
  (setq agent-shell-agent-configs
        (list (agent-shell-anthropic-make-claude-code-config)
              (agent-shell-openai-make-codex-config)))
  ;; On resume, show the last exchange instead of only the session title
  ;; ('full replays everything; slow on long sessions).
  (setq agent-shell-session-restore-verbosity 'last)
  ;; C-c C-c stops the turn at once, like Esc in the CLI.
  (setq agent-shell-confirm-interrupt nil)
  ;; Shift+RET adds a line in insert state, as in the Claude Code TUI.
  (map! :map agent-shell-mode-map :i "S-<return>" #'newline)
  ;; Steer a busy turn (Claude stops and takes the new prompt) without Alt:
  ;; C-RET instead of M-RET, here and in the compose buffer. Overrides Doom's
  ;; C-RET (newline-below) in these buffers only.
  (map! :map agent-shell-mode-map :ni "C-<return>" #'agent-shell-submit-override
        :map agent-shell-viewport-edit-mode-map :ni "C-<return>" #'agent-shell-viewport-compose-send-override)
  ;; C-o unfolds every tool call (full command and output), thought and message
  ;; at once, and folds them back, like Ctrl+O in the Claude Code CLI. Shadows
  ;; evil's C-o (jump back / one normal command) in agent shells only.
  (map! :map agent-shell-mode-map :ni "C-o" #'agent-shell-ui-toggle-all-fragments)
  ;; Proposed-edit diffs take one-key answers (y accept, C-c C-c reject, q
  ;; close); in normal state evil would take y and q, so start them in Emacs
  ;; state (C-z switches back).
  (set-evil-initial-state! 'agent-shell-diff-mode 'emacs))

;;;; External Tools

;; Apheleia: run formatters locally even for remote files
(setq apheleia-remote-algorithm 'local)

;;; Emacs Everywhere (Wayland: Umbriel, Niri)
(after! emacs-everywhere
  (require 'ox-gfm)

  (setq emacs-everywhere-frame-parameters
        '((name . "emacs-everywhere")
          (fullscreen . nil)
          (width . 120)
          (height . 60)))

  ;; Niri IPC
  (defun my-emacs-everywhere/niri-socket ()
    "Return the IPC socket path of the running niri, or nil.
The socket name embeds niri's PID, so it changes between sessions.
Prefer one whose PID is still alive; fall back to the newest."
    (let ((sockets (let ((rundir (format "/run/user/%d/" (user-uid))))
                     (and (file-directory-p rundir)
                          (directory-files rundir t "\\`niri\\..*\\.sock\\'" t)))))
      (or (seq-find (lambda (sock)
                      (and (string-match "\\.\\([0-9]+\\)\\.sock\\'" sock)
                           (file-directory-p (concat "/proc/" (match-string 1 sock)))))
                    sockets)
          (car (sort sockets #'file-newer-than-file-p)))))

  (defun my-emacs-everywhere/update-niri-socket ()
    "Point NIRI_SOCKET at the running niri.
Re-resolved on every invocation: the daemon may have started before niri
existed, or outlived a niri restart, and either leaves a stale value."
    (if-let* ((socket (my-emacs-everywhere/niri-socket)))
        (setenv "NIRI_SOCKET" socket)
      (message "[emacs-everywhere] Could not find an active niri socket")))

  (defun my-emacs-everywhere/app-info-niri ()
    "Return info on the focused window via niri IPC."
    (require 'json)
    (my-emacs-everywhere/update-niri-socket)
    (let ((json-raw (emacs-everywhere--call "niri" "msg" "-j" "focused-window")))
      (when (string-prefix-p "Error" json-raw)
        (error "[emacs-everywhere] %s (NIRI_SOCKET=%s)" json-raw (getenv "NIRI_SOCKET")))
      (let-alist (json-read-from-string json-raw)
        (make-emacs-everywhere-app
         :id (if (numberp .id) (number-to-string .id) .id)
         :class .app_id :title .title :geometry nil))))

  ;; Umbriel IPC. No socket to resolve: the CLI finds the compositor itself.
  (defun my-emacs-everywhere/app-info-umbriel ()
    "Return info on the active window via Umbriel IPC.
`umbriel windows' marks one window per workspace as focused, so match on
`active' instead -- exactly one window carries it."
    (require 'json)
    (let ((json-raw (emacs-everywhere--call "umbriel" "windows" "--json")))
      (when (string-prefix-p "Error" json-raw)
        (error "[emacs-everywhere] %s" json-raw))
      (let ((window (seq-find (lambda (w) (eq t (alist-get 'active w)))
                              (append (json-read-from-string json-raw) nil))))
        (unless window
          (error "[emacs-everywhere] No active window reported by umbriel"))
        (let-alist window
          (make-emacs-everywhere-app
           :id (if (numberp .id) (number-to-string .id) .id)
           :class .app_id :title .title :geometry nil)))))

  ;; `:app everywhere' registers its own (wayland . niri) entry, and later
  ;; matches win in `emacs-everywhere--configure-system' -- so drop any other
  ;; entry for our compositors and keep ours last.  Idempotent, unlike a plain
  ;; `append'.  Both stay registered: which one applies follows
  ;; XDG_CURRENT_DESKTOP, so booting the niri session still works.
  (setq emacs-everywhere-system-configs
        (append (seq-remove (lambda (conf)
                              (member (car conf) '((wayland . niri)
                                                   (wayland . umbriel))))
                            emacs-everywhere-system-configs)
                (list '((wayland . niri)
                        :copy-command ("sh" "-c" "wl-copy < %f")
                        :focus-command ("niri" "msg" "action" "focus-window" "--id" "%w")
                        :info-function my-emacs-everywhere/app-info-niri)
                      '((wayland . umbriel)
                        :copy-command ("sh" "-c" "wl-copy < %f")
                        :focus-command ("umbriel" "msg" "window-focus" "%w")
                        :info-function my-emacs-everywhere/app-info-umbriel))))

  ;; Don't spell-check on entry. `flyspell-buffer' hands the region to aspell and
  ;; deadlocks in pselect(), wedging the entire daemon -- emacsclient can't even
  ;; reach it, so the only recovery is killing emacs. Two gdb backtraces on
  ;; 2026-08-09 both landed in:
  ;;   emacs-everywhere-init-spell-check -> flyspell-buffer -> flyspell-large-region
  ;; Rebinding `flyspell-large-region' to nil for these buffers did not take, so
  ;; drop the hook instead. flyspell-mode still works if enabled by hand.
  (remove-hook 'emacs-everywhere-init-hooks #'emacs-everywhere-init-spell-check)

  ;; ZZ: call finish directly (evil-save-and-close destroys frame before paste)
  (map! :map emacs-everywhere-mode-map :n "ZZ" #'emacs-everywhere-finish)

  ;; Paste: sleep for async focus transfer before wtype fires.
  ;; Keyed on the compositor, not the desktop: niri and Umbriel both need it.
  (defadvice! my/emacs-everywhere-wayland-paste-a (&rest _)
    :after #'emacs-everywhere--configure-system
    (when (eq (car (emacs-everywhere--system-compositor)) 'wayland)
      (setq emacs-everywhere--paste-command
            '("sh" "-c" "sleep 0.15 && wtype -M ctrl -k v -m ctrl"))))

  ;; Empty buffer: Ctrl+A BackSpace (wl-copy can't copy empty)
  (defadvice! my/emacs-everywhere-empty-buffer-a (oldfn &optional abort)
    :around #'emacs-everywhere-finish
    (if (and emacs-everywhere-mode (not abort)
             (not (equal emacs-everywhere--contents (buffer-string)))
             (string-empty-p (buffer-string)))
        (let ((emacs-everywhere--paste-command
               '("sh" "-c" "sleep 0.15 && wtype -M ctrl -k a -m ctrl && wtype -k BackSpace")))
          (funcall oldfn abort))
      (funcall oldfn abort)))

  ;; Selection: Ctrl+A Ctrl+C before frame opens, save/restore clipboard
  (defvar my/emacs-everywhere--grabbed-text nil)

  (defadvice! my/emacs-everywhere-grab-input-a (oldfn &rest args)
    :around #'emacs-everywhere
    (setq my/emacs-everywhere--grabbed-text nil)
    (when (eq (car (emacs-everywhere--system-compositor)) 'wayland)
      (let ((saved (with-temp-buffer
                     (when (zerop (call-process "wl-paste" nil '(t nil) nil "--no-newline"))
                       (buffer-string)))))
        (call-process "wl-copy" nil nil nil "--clear")
        (call-process "wtype" nil nil nil "-M" "ctrl" "-k" "a" "-m" "ctrl")
        (sleep-for 0.05)
        (call-process "wtype" nil nil nil "-M" "ctrl" "-k" "c" "-m" "ctrl")
        (sleep-for 0.1)
        (setq my/emacs-everywhere--grabbed-text
              (with-temp-buffer
                (when (zerop (call-process "wl-paste" nil '(t nil) nil "--no-newline"))
                  (buffer-string))))
        (if (and saved (not (string-empty-p saved)))
            (with-temp-buffer
              (insert saved)
              (call-process-region (point-min) (point-max) "wl-copy" nil nil nil))
          (call-process "wl-copy" nil nil nil "--clear"))))
    (apply oldfn args))

  (defun my/emacs-everywhere-insert-selection ()
    "Insert grabbed text on Wayland, or PRIMARY on X11."
    (pcase (car (emacs-everywhere--system-compositor))
      ('wayland
       (when (and my/emacs-everywhere--grabbed-text
                  (not (string-empty-p my/emacs-everywhere--grabbed-text)))
         (insert my/emacs-everywhere--grabbed-text)))
      (_ (when-let ((selection (gui-get-selection 'PRIMARY 'UTF8_STRING)))
           (gui-backend-set-selection 'PRIMARY "")
           (insert selection))))
    (when (and (eq major-mode 'org-mode)
               (emacs-everywhere-markdown-p)
               (executable-find "pandoc"))
      (apply #'call-process-region
             (point-min) (point-max) "pandoc" t t t
             emacs-everywhere-pandoc-md-args)
      (deactivate-mark) (goto-char (point-max)))
    (cond ((bound-and-true-p evil-local-mode) (evil-insert-state))))

  (setq emacs-everywhere-init-hooks
        (mapcar (lambda (h) (if (eq h 'emacs-everywhere-insert-selection)
                                #'my/emacs-everywhere-insert-selection h))
                emacs-everywhere-init-hooks)))

;;; TUI Clipboard — OSC 52 clipboard support for terminal Emacs
(setq xterm-extra-capabilities '(getSelection setSelection modifyOtherKeys))
