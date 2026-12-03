# Hidden checks for article-export-csv.
POST {{host}}/api/users
{"user": {"username": "ec_a_{{uid}}", "email": "ec_a_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "ec_b_{{uid}}", "email": "ec_b_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
other: jsonpath "$.user.token"

# No token.
GET {{host}}/api/user/articles.csv
HTTP 401

# No articles yet: header only.
GET {{host}}/api/user/articles.csv
Authorization: Token {{token}}
HTTP 200
[Asserts]
header "Content-Type" == "text/csv; charset=utf-8"
body == "slug,title,createdAt,favoritesCount\n"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Csv {{uid}} Plain", "description": "d", "body": "b"}}
HTTP 201
[Captures]
created1: jsonpath "$.article.createdAt"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Csv {{uid}} Comma, and \"quote\"", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug2: jsonpath "$.article.slug"
created2: jsonpath "$.article.createdAt"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Csv {{uid}} Line1\nLine2", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug3: jsonpath "$.article.slug"
created3: jsonpath "$.article.createdAt"

POST {{host}}/api/articles
Authorization: Token {{other}}
{"article": {"title": "Csv {{uid}} Not mine", "description": "d", "body": "b"}}
HTTP 201

POST {{host}}/api/articles/{{slug2}}/favorite
Authorization: Token {{other}}
HTTP 200

POST {{host}}/api/articles/{{slug2}}/favorite
Authorization: Token {{token}}
HTTP 200

# Newest first, quoting, favorites count, createdAt as in the JSON API, the other author's article left out.
GET {{host}}/api/user/articles.csv
Authorization: Token {{token}}
HTTP 200
[Asserts]
header "Content-Type" == "text/csv; charset=utf-8"
body == "slug,title,createdAt,favoritesCount\n{{slug3}},\"Csv {{uid}} Line1\nLine2\",{{created3}},0\n{{slug2}},\"Csv {{uid}} Comma, and \"\"quote\"\"\",{{created2}},2\ncsv-{{uid}}-plain,Csv {{uid}} Plain,{{created1}},0\n"
