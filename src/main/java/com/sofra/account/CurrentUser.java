package com.sofra.account;

import java.io.Serializable;
import org.springframework.stereotype.Component;
import org.springframework.web.context.annotation.SessionScope;

/** Oturumda giriş yapmış kullanıcı. Giriş yoksa user null. */
@Component
@SessionScope
public class CurrentUser implements Serializable {

    private User user;

    public User get() {
        return user;
    }

    public boolean loggedIn() {
        return user != null;
    }

    public void set(User user) {
        this.user = user;
    }

    public void clear() {
        user = null;
    }
}
