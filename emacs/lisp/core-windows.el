;;; core-windows.el --- Where buffers get displayed -*- lexical-binding: t; -*-

;;; Commentary:

;; Generic `display-buffer-alist' rules.  Rules for a specific package
;; live in that package's module.  `add-to-list' prepends, so the most
;; specific rules are added last.

;;; Code:

;; Special buffers replace the current window.
(add-to-list 'display-buffer-alist
 '("\\*"
   (display-buffer-reuse-window display-buffer-same-window)
   (reusable-frames . visible)))

;; Keep the compile log from taking over the current window.
(add-to-list 'display-buffer-alist
 '("\\*Compile-Log\\*"
   (display-buffer-use-some-frame)))

;; Documentation pops up next to the code it documents.
(add-to-list 'display-buffer-alist
 '("\\*eldoc\\|\\*Help\\*\\|\\*corfu"
   (display-buffer-reuse-window
    display-buffer-pop-up-window
    display-buffer-use-least-recent-window)
   (inhibit-same-window . t)
   (reusable-frames . nil)))

(provide 'core-windows)
;;; core-windows.el ends here
