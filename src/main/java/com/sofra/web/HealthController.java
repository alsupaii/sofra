package com.sofra.web;

import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/** Canlı sürümün ayakta olduğunu ve veritabanının dolu olduğunu gösterir. */
@RestController
public class HealthController {

    private final SiteInfo site;

    public HealthController(SiteInfo site) {
        this.site = site;
    }

    @GetMapping("/health")
    public Map<String, Object> health() {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("status", "UP");
        body.put("version", site.version());
        body.put("recipes", site.count("recipe"));
        body.put("prices", site.count("price_snapshot"));
        body.put("priceDate", site.priceDate());
        return body;
    }
}
