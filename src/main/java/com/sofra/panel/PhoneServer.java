package com.sofra.panel;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;

/**
 * Telefon sunucusuyla konuşur: USB üzerinden adb, sonra anahtarla SSH.
 * Telefondaki işi ~/.sofra/kontrol.sh yapar; bu sınıf yalnız komutu iletir ve "ad=değer" satırlarını okur.
 */
final class PhoneServer {

    static final int LOCAL_SITE_PORT = 8190;

    private final Path adb;
    private final Path ssh;
    private final Path key;
    private final String user;

    PhoneServer() {
        String home = System.getProperty("user.home");
        String local = System.getenv().getOrDefault("LOCALAPPDATA", home + "\\AppData\\Local");
        adb = Path.of(env("SOFRA_ADB", local + "\\Android\\platform-tools\\adb.exe"));
        ssh = Path.of(env("SOFRA_SSH", "C:\\Windows\\System32\\OpenSSH\\ssh.exe"));
        key = Path.of(env("SOFRA_SSH_KEY", home + "\\.ssh\\id_ed25519_telefon"));
        user = env("SOFRA_SSH_USER", "u0_a388");
    }

    /** Telefon USB ile bağlı ve hata ayıklama izni verilmiş mi? */
    boolean connected() {
        Result r = run(List.of(adb.toString(), "devices"), 10);
        return r.ok() && r.output().lines().anyMatch(l -> l.endsWith("\tdevice"));
    }

    /** Telefonun pil yüzdesi (adb dumpsys). Okunamazsa "?". */
    String battery() {
        Result r = run(List.of(adb.toString(), "shell", "dumpsys", "battery"), 10);
        return r.output().lines().map(String::trim).filter(l -> l.startsWith("level:"))
                .map(l -> l.substring(6).trim()).findFirst().orElse("?");
    }

    /** SSH (8022) ve site (telefonda 8090 → bilgisayarda 8190) için USB yönlendirmesi. */
    void forwardPorts() {
        run(List.of(adb.toString(), "forward", "tcp:8022", "tcp:8022"), 10);
        run(List.of(adb.toString(), "forward", "tcp:" + LOCAL_SITE_PORT, "tcp:8090"), 10);
    }

    /** Telefonda kontrol.sh komutunu çalıştırır. Sonuç: durum değerleri ve varsa hata satırları. */
    Status command(String action) {
        forwardPorts();
        Result r = run(List.of(ssh.toString(), "-i", key.toString(), "-p", "8022", "-o", "BatchMode=yes",
                "-o", "ConnectTimeout=6", "-o", "StrictHostKeyChecking=accept-new", user + "@127.0.0.1",
                "bash ~/.sofra/kontrol.sh " + action), 240);
        Map<String, String> values = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        List<Member> members = new ArrayList<>();
        for (String line : r.output().split("\\R")) {
            int eq = line.indexOf('=');
            if (line.startsWith("uye=")) {
                String[] f = line.substring(4).split("\t", -1);
                if (f.length == 5) {
                    members.add(new Member(Long.parseLong(f[0]), f[1], f[2], f[3], f[4]));
                }
            } else if (line.startsWith("HATA")) {
                errors.add(line.substring(4).trim());
            } else if (eq > 0 && !line.contains(" ")) {
                values.put(line.substring(0, eq), line.substring(eq + 1));
            }
        }
        if (!r.ok() && values.isEmpty()) {
            errors.add("Telefona bağlanılamadı. Kablo takılı mı, Termux açık mı? (" + r.output().strip() + ")");
        }
        return new Status(values, errors, members);
    }

    /** Sitenin kayıtlı bir üyesi. Şifre ve şifre özeti panele hiç gelmez. */
    record Member(long id, String name, String email, String joined, String orders) {
    }

    boolean toolsPresent() {
        return Files.exists(adb) && Files.exists(ssh) && Files.exists(key);
    }

    String missingTools() {
        List<String> missing = new ArrayList<>();
        if (!Files.exists(adb)) {
            missing.add("adb (" + adb + ")");
        }
        if (!Files.exists(ssh)) {
            missing.add("ssh (" + ssh + ")");
        }
        if (!Files.exists(key)) {
            missing.add("SSH anahtarı (" + key + ")");
        }
        return String.join(", ", missing);
    }

    /** Telefondaki durum: db, site, yayin (0/1), link, pil. */
    record Status(Map<String, String> values, List<String> errors, List<Member> members) {

        boolean on(String name) {
            return "1".equals(values.get(name));
        }

        String link() {
            return values.getOrDefault("link", "");
        }
    }

    private record Result(boolean ok, String output) {
    }

    private static Result run(List<String> cmd, int timeoutSeconds) {
        try {
            Process p = new ProcessBuilder(cmd).redirectErrorStream(true).start();
            p.getOutputStream().close();
            byte[] out;
            try (InputStream in = p.getInputStream()) {
                if (!p.waitFor(timeoutSeconds, TimeUnit.SECONDS)) {
                    p.destroyForcibly();
                    return new Result(false, "zaman aşımı");
                }
                out = in.readAllBytes();
            }
            return new Result(p.exitValue() == 0, new String(out, StandardCharsets.UTF_8));
        } catch (IOException e) {
            return new Result(false, e.getMessage());
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return new Result(false, "kesildi");
        }
    }

    private static String env(String name, String fallback) {
        String v = System.getenv(name);
        return v == null || v.isBlank() ? fallback : v;
    }
}
