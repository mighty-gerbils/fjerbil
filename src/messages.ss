;;; messages.ss: fj's texts, in Fluent. A module of its own: it takes long to compile.
(import :std/text/include)
(export #t)
(def en (string-append "\n" (include-text "../data/locale/en-US.ftl")))
(def de (string-append "\n" (include-text "../data/locale/de-DE.ftl")))
(def zh (string-append "\n" (include-text "../data/locale/zh-Hans.ftl")))
