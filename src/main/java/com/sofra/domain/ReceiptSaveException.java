package com.sofra.domain;

import java.io.IOException;
import java.nio.file.Path;

/** Fiş dosyaya yazılamadı. Asıl nedeni (IOException) içinde taşır. */
public class ReceiptSaveException extends SofraException {

    public ReceiptSaveException(Path file, IOException cause) {
        super("Fiş kaydedilemedi: " + file + " (" + cause.getMessage() + ")", cause);
    }
}
