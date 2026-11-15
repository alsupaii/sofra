package com.sofra.domain;

/** Sofra'nın kendi hatalarının ortak üst sınıfı. Alt sınıflar hatanın türünü adıyla söyler. */
public class SofraException extends RuntimeException {

    public SofraException(String message) {
        super(message);
    }

    public SofraException(String message, Throwable cause) {
        super(message, cause);
    }
}
