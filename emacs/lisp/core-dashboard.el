;;; core-dashboard.el --- Startup screen: the lotus and a few keys -*- lexical-binding: t; -*-

;;; Commentary:

;; A centered banner, redrawn when its window is resized, and
;; one-key shortcuts.  Modules for packages add their own shortcuts
;; to `my/dashboard-mode-map'.

;;; Code:

(require 'bind-key)
(require 'core-commands)

(defgroup my/dashboard nil
 "Startup screen."
 :group 'convenience)

(defface my/dashboard-banner
 '((t :inherit font-lock-comment-face))
 "Face of the dashboard banner."
 :group 'my/dashboard)

(defconst my/dashboard-banner
 '("⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣰⣦⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀"
   "⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⠟⠹⣧⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀"
   "⠀⠀⠀⠀⠀⠀⠀⠀⣷⣦⣄⣠⣿⠃⢠⣄⠈⢻⣆⣠⣴⡞⡆⠀⠀⠀⠀⠀⠀⠀"
   "⠀⠀⠀⠀⠀⢀⣀⣀⣿⠀⠈⢻⣇⢀⣾⢟⡄⣸⡿⠋⠀⡇⣇⣀⣀⠀⠀⠀⠀⠀"
   "⠀⣤⣤⣤⣀⣱⢻⠚⠻⣧⣀⠀⢹⡿⠃⠈⢻⣟⠀⢀⣤⠧⠓⣹⣟⣀⣤⣤⣤⡀"
   "⠀⠈⠻⣧⠉⠛⣽⠀⠀⠀⠙⣷⡿⠁⠀⠀⠀⢻⣶⠛⠁⠀⠀⡟⠟⠉⣵⡟⠁⠀"
   "⠀⠀⠀⠹⣧⡀⠏⡇⠀⠀⠀⣿⠁⠀⠀⠀⠀⠀⣿⡄⠀⠀⢠⢷⠀⣼⡟⠀⠀⠀"
   "⠀⠀⠀⠀⠙⣟⢼⡹⡄⠀⠀⣿⡄⠀⠀⠀⠀⢀⣿⡇⠀⢀⣞⣦⢾⠟⠀⠀⠀⠀"
   "⠀⠠⢶⣿⣛⠛⢒⣭⢻⣶⣤⣹⣿⣤⣀⣀⣠⣾⣟⣠⣔⡛⢫⣐⠛⢛⣻⣶⠆⠀"
   "⠀⠀⠀⠉⣻⡽⠛⠉⠁⠀⠉⢙⣿⠖⠒⠛⠻⣿⡋⠉⠁⠈⠉⠙⢿⣿⠉⠀⠀⠀"
   "⠀⠀⠀⠸⠿⠷⠒⣦⣤⣴⣶⢿⣿⡀⠀⠀⠀⣽⡿⢷⣦⠤⢤⡖⠶⠿⠧⠀⠀⠀"
   "⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠛⢿⣦⣴⡾⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀"
   "⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⠟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀")
 "Lines of the dashboard banner.")

(defconst my/dashboard-buffer-name "*dashboard*"
 "Name of the dashboard buffer.")

(defun my/dashboard-render (&optional window)
 "Draw the banner centered in WINDOW.
WINDOW defaults to a window showing the dashboard, or the selected one."
 (let* ((window (or window (get-buffer-window nil t) (selected-window)))
        (banner-width (apply #'max (mapcar #'string-width my/dashboard-banner)))
        (top (max 0 (/ (- (window-body-height window) (length my/dashboard-banner)) 2)))
        ;; Aligned to the center of the text area by the display
        ;; engine, not padded with spaces: margins set by
        ;; `olivetti-mode' after the drawing then keep it centered.
        (indent (propertize " " 'display
                 `(space :align-to (- center ,(/ banner-width 2.0)))))
        (inhibit-read-only t))
  (erase-buffer)
  (insert (make-string top ?\n))
  (dolist (line my/dashboard-banner)
   (insert indent
    (propertize line 'face 'my/dashboard-banner)
    "\n"))
  (goto-char (point-min))))

(defun my/dashboard--on-resize (window)
 "Redraw the dashboard shown in WINDOW."
 (with-current-buffer (window-buffer window)
  (my/dashboard-render window)))

(define-derived-mode my/dashboard-mode special-mode "Dashboard"
 "Major mode of the startup screen."
 (setq-local cursor-type nil)
 (setq-local revert-buffer-function
  (lambda (&rest _) (my/dashboard-render)))
 (add-hook 'window-size-change-functions #'my/dashboard--on-resize nil t))

(defun my/dashboard ()
 "Show the dashboard and return its buffer."
 (interactive)
 (let ((buffer (get-buffer-create my/dashboard-buffer-name)))
  (switch-to-buffer buffer)
  (unless (derived-mode-p 'my/dashboard-mode)
   (my/dashboard-mode))
  (my/dashboard-render (selected-window))
  buffer))

(bind-keys :map my/dashboard-mode-map
 ("a" . my/open-notes-actions)
 ("b" . switch-to-buffer)
 ("f" . find-file)
 ("M" . compose-mail)
 ("p" . project-switch-project)
 ("r" . recentf-open))

;; The "r" shortcut lists recent files.
(recentf-mode 1)

(setq initial-buffer-choice #'my/dashboard)

(provide 'core-dashboard)
;;; core-dashboard.el ends here
