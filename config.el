;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;;;; User Information
(setq user-full-name "Jeremy Shi"
      user-mail-address "jeremyshijj@proton.me")

;;;; Environment Setup
;; Force POSIX shell for compatibility
(setq shell-file-name (executable-find "bash"))

;;;; Appearance
(setq doom-theme 'gruvbox-dark-soft)
;; As a daemon, Doom loads the theme only when the first frame opens, so that
;; frame is first drawn in Emacs's default faces. Load the theme before any
;; frame exists instead, so every frame is created already themed.
(when (daemonp)
  (add-hook 'doom-after-init-hook #'doom-init-theme-h)
  (add-hook! 'server-after-make-frame-hook :depth -90
    (defun +theme-refresh-on-first-frame-h ()
      "Rerun the theme hooks that read colors off a frame, now that one exists."
      (remove-hook 'server-after-make-frame-hook #'+theme-refresh-on-first-frame-h)
      ;; Evil has already painted this frame's cursor with the color it read
      ;; from the daemon's terminal frame; go back to the theme's.
      (face-spec-recalc 'cursor (selected-frame))
      (doom-run-hooks 'doom-load-theme-hook))))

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
;; Doom (8f3d0d4b, 2026-12-03) turns GTK's input-method context off to speed
;; up the first frame. That also disables everything it provides: fcitx5 input
;; and Ctrl+Shift+U Unicode entry.
(when (boundp 'pgtk-use-im-context-on-new-connection)
  (setq pgtk-use-im-context-on-new-connection t))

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

(after! gdscript-mode
  (setq gdscript-tab-width 2
        gdscript-indent-offset 2))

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
  ;; On resume, show the last few exchanges instead of only the session title
  ;; ('full replays everything; slow on long sessions).
  (setq agent-shell-session-restore-verbosity 'last)
  (defvar +agent-shell-restore-turns 3
    "How many of the latest exchanges to show when a session is resumed.")
  (defadvice! +agent-shell-restore-last-turns-a (turns)
    "Make the `last' restore verbosity show `+agent-shell-restore-turns' exchanges.
agent-shell has no setting for this and renders only the final turn, so hand it
the latest turns joined into one."
    :filter-return #'agent-shell--pop-pending-restore
    (if (and turns (eq agent-shell-session-restore-verbosity 'last))
        (append (butlast turns +agent-shell-restore-turns)
                (list (apply #'append (last turns +agent-shell-restore-turns))))
      turns))
  ;; Keep text to 80 columns with real newlines. My input is auto-filled as I
  ;; type. Claude's prose, list items and quotes are re-filled when a turn ends.
  ;; Code blocks and tables are left as they are.
  ;; Until a reply gets its newlines (while it streams, or when it arrives
  ;; outside a turn, which has no event of its own) the display wraps it. That
  ;; area has to be wider than the hard wrap by at least the deepest indent
  ;; agent-shell adds (4, for code blocks), or it would re-wrap lines already
  ;; filled to 80. It is wider still so that most code lines, which the display
  ;; folds like any other, fit on one row.
  (defvar +agent-shell-wrap-width 80
    "Columns that agent-shell text is wrapped to, indentation included.")

  (defvar +agent-shell-display-width 100
    "Columns of the area that agent-shell text is displayed in.")

  (defvar-local +agent-shell--filled-to nil
    "Marker on the last reply line already filled, or nil before the first pass.")

  (defun +agent-shell--fill-nobreak-p ()
    "Non-nil where a line break would read as block markup or split a link."
    (or (looking-at-p (rx (* (any " \t"))
                          (or (seq (any "-+*") (any " \t"))
                              (seq (+ digit) (any ".)") (any " \t"))
                              (seq (+ "#") (any " \t"))
                              (>= 3 (any "-=_*"))
                              ">" "|" "```" "~~~")))
        ;; The prefix put after a break inside a link would become part of it.
        (let ((url (get-text-property (point) 'agent-shell-markdown-url)))
          (and url
               (> (point) (point-min))
               (equal url (get-text-property (1- (point))
                                             'agent-shell-markdown-url))))))

  (defun +agent-shell--reply-line-p (bol)
    "Non-nil when the line at BOL is part of one of Claude's replies."
    (and (eq (get-text-property bol 'agent-shell-ui-section) 'body)
         (string-suffix-p "agent_message_chunk"
                          (format "%s" (map-elt (get-text-property bol 'agent-shell-ui-state)
                                                :qualified-id)))))

  (defun +agent-shell--fill-line (bol eol)
    "Fill the line from BOL to EOL: one paragraph, list item or quote line."
    (let* ((width (- +agent-shell-wrap-width
                     (string-width (or (get-text-property bol 'line-prefix) ""))))
           (prefix
            (if (get-text-property bol 'agent-shell-markdown-blockquote-rendered)
                ;; A quote's later lines repeat its "> ", copied with its
                ;; properties so they draw the same bar.
                (buffer-substring bol (min eol (+ bol 2)))
              ;; A list item's later lines line up with its text, past the
              ;; marker.
              (save-excursion
                (goto-char bol)
                (when (looking-at (rx (* (any " \t"))
                                      (? (or (not (any alnum space))
                                             (seq (+ digit) (any ".)")))
                                         (+ (any " \t")))))
                  (make-string (string-width (match-string 0)) ?\s)))))
           (text (buffer-substring bol eol)))
      ;; Filled in a scratch buffer.  Chat mode's labels are overlays, and the
      ;; one for my prompt covers text drawn as a turn ends or a session is
      ;; restored, hiding it from the column functions filling relies on.
      (when (> (string-width text) width)
        (let ((filled (with-temp-buffer
                        (insert text)
                        (let ((fill-column width)
                              (fill-prefix prefix))
                          (fill-region-as-paragraph (point-min) (point-max) nil t))
                        (buffer-string))))
          (unless (string= filled text)
            (goto-char bol)
            (insert filled)
            (delete-region (point) (+ (point) (length text))))))))

  (defun +agent-shell-fill-replies (&optional start end)
    "Hard-wrap the prose, list items and quotes of Claude's replies from START to END.
Return the start of the last reply line seen, or nil when there was none."
    (interactive)
    (let ((inhibit-read-only t)
          (buffer-undo-list t)
          (sentence-end-double-space nil)
          (fill-nobreak-predicate (cons #'+agent-shell--fill-nobreak-p
                                        fill-nobreak-predicate))
          (end (copy-marker (or end (point-max))))
          raw-fence last-reply)
      (save-excursion
        (goto-char (or start (point-min)))
        (beginning-of-line)
        (while (< (point) end)
          (let* ((bol (point))
                 (eol (copy-marker (line-end-position)))
                 (reply (+agent-shell--reply-line-p bol)))
            (when reply
              (setq last-reply bol))
            (cond
             ((not reply)
              (setq raw-fence nil))
             ;; A code block whose closing fence never arrived is still raw text.
             ((looking-at-p (rx (* (any " \t")) (or "```" "~~~")))
              (setq raw-fence (not raw-fence)))
             ((or raw-fence
                  (looking-at-p (rx (* (any " \t")) "|"))
                  (get-text-property bol 'agent-shell-markdown-source-block-rendered)
                  (get-text-property bol 'agent-shell-markdown-table-source)
                  ;; A quote's bar is its ">" under a display property.  Anything
                  ;; else drawn that way (an image, say) is left alone.
                  (text-property-not-all
                   (if (get-text-property bol 'agent-shell-markdown-blockquote-rendered)
                       (min eol (1+ bol))
                     bol)
                   eol 'display nil)))
             (t (+agent-shell--fill-line bol eol)))
            (goto-char eol)
            (set-marker eol nil)
            (forward-line 1))))
      (set-marker end nil)
      last-reply))

  (defun +agent-shell--fill-new (buffer)
    "Fill the replies in BUFFER that came after the last ones filled.
New replies are always added below the existing ones, so everything above
`+agent-shell--filled-to' is done.  That holds for a reply that arrived
outside a turn too, even with a message of mine sent after it."
    (when (buffer-live-p buffer)
      (with-current-buffer buffer
        ;; Never let a wrapping problem interrupt the end of a turn.
        (with-demoted-errors "agent-shell wrap: %S"
          (when-let* ((last (+agent-shell-fill-replies
                             (and +agent-shell--filled-to
                                  (marker-position +agent-shell--filled-to)))))
            (if +agent-shell--filled-to
                (set-marker +agent-shell--filled-to last)
              (setq +agent-shell--filled-to (copy-marker last))))))))

  (add-hook! 'agent-shell-mode-hook
    (defun +agent-shell-wrap-h ()
      ;; Break my own input with real newlines as I type past the width.
      (setq-local fill-column +agent-shell-wrap-width)
      (auto-fill-mode 1)
      (setq-local visual-fill-column-width +agent-shell-display-width)
      (visual-line-mode 1)
      (visual-fill-column-mode 1)
      ;; The shell's state, which holds its subscriptions, is created just
      ;; after this hook runs.
      (let ((buffer (current-buffer)))
        (run-at-time
         0 nil
         (lambda ()
           (when (and (buffer-live-p buffer)
                      (buffer-local-value 'agent-shell--state buffer))
             (dolist (event '(turn-complete session-restored))
               (agent-shell-subscribe-to
                :shell-buffer buffer :event event
                :on-event (lambda (_) (+agent-shell--fill-new buffer))))))))))
  ;; C-c C-c stops the turn at once, like Esc in the CLI.
  (setq agent-shell-confirm-interrupt nil)
  ;; Shift+RET adds a line in insert state, as in the Claude Code TUI.
  (map! :map agent-shell-mode-map :i "S-<return>" #'newline)
  ;; Steer a busy turn (Claude stops and takes the new prompt) without Alt:
  ;; C-RET instead of M-RET, here and in the compose buffer. Overrides Doom's
  ;; C-RET (newline-below) in these buffers only.
  (map! :map agent-shell-mode-map :ni "C-<return>" #'agent-shell-submit-override
        :map agent-shell-viewport-edit-mode-map :ni "C-<return>" #'agent-shell-viewport-compose-send-override)
  ;; C-o unfolds every tool call (full command and output) and thought in the
  ;; latest response, or folds them back, like Ctrl+O in the Claude Code CLI.
  ;; agent-shell's own toggle-all walks the whole buffer, which is slow in long
  ;; sessions. Shadows evil's C-o (jump back / one normal command) in agent
  ;; shells only.
  (defun +agent-shell-toggle-latest-response ()
    "Unfold everything in the latest response, or fold it all if nothing is folded."
    (interactive)
    (let* ((start (or (and comint-last-input-start
                           (marker-position comint-last-input-start))
                      (point-min)))
           (each-fold
            (lambda (fn)
              ;; Call FN with point on each fold in the response. Unfolding
              ;; can change the fold's text, so its end is looked up again
              ;; afterwards; reusing the end found before (as
              ;; agent-shell-ui-toggle-all-fragments does) skipped folds.
              (save-excursion
                (goto-char start)
                (let (match seen)
                  (while (setq match (text-property-search-forward
                                      'agent-shell-ui-state nil
                                      (lambda (_ state) (and state (map-elt state :navigatable)))
                                      t))
                    (let* ((pos (prop-match-beginning match))
                           (id (map-elt (get-text-property pos 'agent-shell-ui-state)
                                        :qualified-id)))
                      (unless (member id seen)
                        (push id seen)
                        (goto-char pos)
                        (funcall fn))
                      (goto-char (next-single-property-change
                                  pos 'agent-shell-ui-state nil (point-max)))))))))
           (folded-p (lambda ()
                       (map-elt (get-text-property (point) 'agent-shell-ui-state) :collapsed)))
           (fold t))
      (funcall each-fold (lambda () (when (funcall folded-p) (setq fold nil))))
      (funcall each-fold (lambda ()
                           (unless (eq fold (and (funcall folded-p) t))
                             (agent-shell-ui--toggle-fragment-at-point))))))
  (map! :map agent-shell-mode-map :ni "C-o" #'+agent-shell-toggle-latest-response)
  ;; Proposed-edit diffs take one-key answers (y accept, C-c C-c reject, q
  ;; close); in normal state evil would take y and q, so start them in Emacs
  ;; state (C-z switches back).
  (set-evil-initial-state! 'agent-shell-diff-mode 'emacs))

;;;; Commit messages from Claude Code
;; `c g' in magit's commit menu has Claude write the message from the staged
;; diff; `SPC m g' does the same inside a commit buffer. It calls the Claude
;; Code CLI, so it uses that login. (:tools llm is off; its gptel-magit used
;; the same key.) Messages follow Linux kernel style.

(defvar +magit-claude-commit-prompt
  "You write git commit messages in Linux kernel style, as described in the \
kernel's Documentation/process/submitting-patches.rst. The user sends recent \
commit subjects for the changed files and a diff. Write one commit message for \
the diff.

Subject line:
- Format: `subsystem: Summary phrase'. The prefix names the area the change \
touches, in lowercase, taken from the path or component, for example `mm:', \
`drm/amdgpu:' or `agent-shell:'. Reuse a prefix from the recent subjects when \
one fits.
- Never use a Conventional Commits type such as feat:, fix:, chore: or \
refactor: as the prefix, even if the recent subjects do.
- Summary phrase: imperative mood (`Fix', `Add'; not `Fixed', `Adds'), first \
letter capitalized, no trailing period.
- At most 72 characters in total; shorter is better.

Body:
- A blank line after the subject, then plain prose wrapped at 72 characters. \
No Markdown and no headings. A short list with `- ' items is fine when the \
change has several independent parts.
- Say first what problem or need the change answers, then what the change \
does about it. Use imperative mood (`Make X do Y'), never `This patch' or `I'.
- State only motives the diff makes evident. Do not invent reasons, bug \
reports or test results. If the diff shows no motive, describe the behavior \
before and after.
- Keep it as short as the change allows. A trivial change such as a typo fix \
or a version bump needs no body.

Do not add trailers such as Signed-off-by, Fixes, Reviewed-by or \
Co-authored-by; the committer adds those.

Reply with the commit message only: no code fences, no commentary."
  "System prompt for `+magit--claude-commit-message'.")

;; Sonnet doesn't reliably wrap the body, so do it here.
(defun +magit--fill-commit-message (text)
  "Wrap the body paragraphs of commit message TEXT that run past 72 columns.
Paragraphs that already fit are left as written, so indented excerpts
such as commands or log output survive."
  (with-temp-buffer
    (insert text)
    (text-mode)
    (setq fill-column 72)
    ;; Each `- ' item is its own paragraph, even without blank lines between.
    (setq-local paragraph-start "[ \t]*$\\|[ \t]*[-*] ")
    (goto-char (point-min))
    (forward-line 1)                    ; the subject stays on one line
    (while (not (eobp))
      (when (> (- (line-end-position) (line-beginning-position)) fill-column)
        (fill-paragraph))
      (forward-line 1))
    (buffer-string)))

(defun +magit--claude-commit-message (callback &optional all)
  "Ask Claude for a commit message and call CALLBACK with it.
The message covers the staged changes, or every change to tracked files
when ALL is non-nil (as `git commit --all' would commit)."
  (let* ((range (if all "HEAD" "--cached"))
         (diff (magit-git-output "diff" range))
         ;; Kernel practice: take the subsystem prefix from the history of
         ;; the files being changed.
         (subjects (apply #'magit-git-output "log" "--format=%s" "-15" "--"
                          (magit-git-lines "diff" "--name-only" range)))
         (limit 200000)
         (out (generate-new-buffer " *claude-commit*"))
         (err (generate-new-buffer " *claude-commit-stderr*")))
    (when (string-empty-p diff)
      (user-error (if all "No changes to commit" "Nothing is staged")))
    (message "Claude is writing the commit message...")
    (let ((proc
           (make-process
            :name "claude-commit" :buffer out :stderr err :noquery t
            :connection-type 'pipe
            ;; A plain completion: no tools, hooks or MCP servers, and no
            ;; session saved to ~/.claude.
            :command (list "claude" "-p" "--model" "sonnet" "--effort" "low"
                           "--tools" "" "--strict-mcp-config"
                           "--no-session-persistence"
                           "--settings" "{\"disableAllHooks\":true}"
                           "--system-prompt" +magit-claude-commit-prompt)
            :sentinel
            (lambda (proc _event)
              (unless (process-live-p proc)
                (let ((text (with-current-buffer out (string-trim (buffer-string))))
                      (errors (with-current-buffer err (string-trim (buffer-string)))))
                  (kill-buffer out)
                  (kill-buffer err)
                  (if (and (zerop (process-exit-status proc))
                           (not (string-empty-p text)))
                      (funcall callback (+magit--fill-commit-message text))
                    (message "Claude commit message failed: %s"
                             (if (string-empty-p errors) text errors)))))))))
      (process-send-string
       proc (concat "Recent commit subjects for the changed files:\n" subjects
                    "\nDiff:\n"
                    (if (> (length diff) limit)
                        (concat (substring diff 0 limit) "\n[diff truncated]")
                      diff)))
      (process-send-eof proc))))

(defun +magit/claude-commit (&optional args)
  "Start a commit whose message Claude wrote from the staged diff.
ARGS are the commit menu's arguments. The message opens for editing."
  (interactive (list (magit-commit-arguments)))
  (let ((directory default-directory))
    (+magit--claude-commit-message
     (lambda (text)
       (let ((default-directory directory))
         (magit-commit-create (append args (list "--message" text "--edit")))))
     (member "--all" args))))

(defun +magit/claude-commit-message ()
  "Have Claude write the message for the commit being edited."
  (interactive)
  (let ((buffer (or (magit-commit-message-buffer)
                    (user-error "No commit message is being edited"))))
    (+magit--claude-commit-message
     (lambda (text)
       (when (buffer-live-p buffer)
         (with-current-buffer buffer
           (save-excursion
             (goto-char (point-min))
             (insert text))))))))

;; Kernel subjects carry a subsystem prefix and run up to about 72 characters;
;; Doom's limit of 50 would flag most of them.
(after! git-commit
  (setq git-commit-summary-max-length 72))

(after! magit
  (transient-append-suffix 'magit-commit #'magit-commit-create
    '("g" "Commit, message by Claude" +magit/claude-commit))
  (map! :map git-commit-mode-map :localleader "g" #'+magit/claude-commit-message))

;;;; Closing frames
;; posframe (vertico's completion pop-up, for one) creates a child frame that
;; uses its parent's minibuffer, then moves the same child frame to whichever
;; frame needs it next without updating that. Emacs won't close a frame whose
;; minibuffer another frame still uses: "Attempt to delete a surrogate
;; minibuffer frame". Before a frame closes, point such child frames at their
;; current parent's minibuffer.
(defadvice! +frame-release-minibuffer-a (&optional frame &rest _)
  :before #'delete-frame
  (let ((frame (or frame (selected-frame))))
    (when (frame-live-p frame)
      (dolist (other (frame-list))
        (when-let* (((eq (window-frame (minibuffer-window other)) frame))
                    ;; FRAME's own child frames are deleted along with it.
                    ((not (or (eq other frame) (frame-ancestor-p frame other))))
                    (parent (frame-parent other))
                    (minibuffer (minibuffer-window parent))
                    ((not (eq (window-frame minibuffer) frame))))
          (set-frame-parameter other 'minibuffer minibuffer))))))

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
