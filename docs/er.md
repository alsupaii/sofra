# Veri modeli (V1 şeması)

Bu diyagram `tools/make_er.py` ile `V1__schema.sql` dosyasından üretilir. Sonraki migration'lar (sipariş, hesap, etiket) bu görünümde yer almaz.

```mermaid
erDiagram
  store_chain {
    int id
    varchar code
    varchar name
  }
  product {
    bigint id
    varchar external_id
    varchar title
    varchar brand
    varchar pack_label
  }
  price_snapshot {
    bigint id
    bigint product_id
    int chain_id
    varchar depot_name
    int price_kurus
    varchar unit_price_text
    datetime index_time
  }
  ingredient {
    bigint id
    varchar name
    string is_staple
  }
  ingredient_product {
    bigint ingredient_id
    bigint product_id
  }
  recipe {
    bigint id
    varchar slug
    varchar title
    int cook_minutes
    int servings
    text method_text
    varchar source_name
    varchar source_url
    string etc
  }
  recipe_ingredient {
    bigint recipe_id
    bigint ingredient_id
    int sort_order
    varchar quantity_text
    varchar usage_note
    int package_count
  }
  product ||--o{ price_snapshot : ""
  store_chain ||--o{ price_snapshot : ""
  ingredient ||--o{ ingredient_product : ""
  product ||--o{ ingredient_product : ""
  recipe ||--o{ recipe_ingredient : ""
  ingredient ||--o{ recipe_ingredient : ""
```
