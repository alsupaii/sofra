package com.sofra.account;

/** Kayıtlı kullanıcı. Şifre özeti burada tutulmaz; yalnız giriş kontrolünde okunur. */
public record User(long id, String email, String displayName, int defaultServings) {
}
