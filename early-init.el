;;; early-init.el --- Frutiger Aero Emacs erken başlangıç ayarları -*- lexical-binding: t; -*-

;; Bu dosya `init.el' ve paket aktivasyonundan önce çalışır.

;; Paketleri bizim sıramızda (package-archives tanımlandıktan sonra) başlatmak için.
(setq package-enable-at-startup nil)

;; Başlangıç hızı: GC eşiğini geçici olarak yükselt, açılış bitince düşür.
(setq gc-cons-threshold 100000000
      gc-cons-percentage 0.6)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold 16777216
                  gc-cons-percentage 0.1)))

;; Açılış sırasında sıkıştırılmış dosya handler kontrollerini azalt (hız kazandırır).
(defvar my/file-name-handler-alist file-name-handler-alist)
(setq file-name-handler-alist nil)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq file-name-handler-alist my/file-name-handler-alist)))

;; Açılış ekranı / mesajları (bizim Frutiger Aero ana ekranımız gösterilecek).
(setq inhibit-startup-screen t
      inhibit-startup-message t
      inhibit-startup-echo-area-message t
      initial-scratch-message nil)

;; Tiling (Hyprland) altında pencere boyutlarının gereksiz yeniden hesaplanmasını önle.
(setq frame-inhibit-implied-resize t)

;; Açılışta araç çubuklarını erken kapat (ekran titremesini önler).
(when (fboundp 'menu-bar-mode) (menu-bar-mode -1))
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

;; Arka plan native derleme uyarılarını mini-echo ekranına düşürme.
(when (boundp 'native-comp-async-report-warnings-errors)
  (setq native-comp-async-report-warnings-errors 'silent))

;;; early-init.el ends here
