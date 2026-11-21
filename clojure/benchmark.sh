#!/bin/bash

source ../helpers.sh

echo -n "Clojure - "
clojure --version | head -n 1
compile clojure -M -e '
  (doseq [f ["cell.clj" "world.clj" "play.clj"]]
    (with-open [r (clojure.lang.LineNumberingPushbackReader. (clojure.java.io/reader f))]
      (try
        (while (not= ::eof (read {:eof ::eof} r)))
        (catch Exception e
          (println (str f ":" (.getLineNumber r) ": " (ex-message e)))
          (System/exit 1)))))'
benchmark clojure -M play.clj
