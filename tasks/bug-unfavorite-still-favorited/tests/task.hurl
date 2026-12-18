# Hidden checks for bug-unfavorite-still-favorited.
POST {{host}}/api/users
{"user": {"username": "fa_{{uid}}", "email": "fa_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
author: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "fb_{{uid}}", "email": "fb_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
fan: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "fc_{{uid}}", "email": "fc_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
fan2: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{author}}
{"article": {"title": "Liked piece {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{fan}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == true
jsonpath "$.article.favoritesCount" == 1

DELETE {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{fan}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == false
jsonpath "$.article.favoritesCount" == 0

GET {{host}}/api/articles/{{slug}}
Authorization: Token {{fan}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == false
jsonpath "$.article.favoritesCount" == 0

GET {{host}}/api/articles?author=fa_{{uid}}
Authorization: Token {{fan}}
HTTP 200
[Asserts]
jsonpath "$.articles[0].favorited" == false
jsonpath "$.articles[0].favoritesCount" == 0

# Favorite again: counts once.
POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{fan}}
HTTP 200
[Asserts]
jsonpath "$.article.favoritesCount" == 1

POST {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{fan2}}
HTTP 200
[Asserts]
jsonpath "$.article.favoritesCount" == 2

DELETE {{host}}/api/articles/{{slug}}/favorite
Authorization: Token {{fan}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == false
jsonpath "$.article.favoritesCount" == 1

GET {{host}}/api/articles/{{slug}}
Authorization: Token {{fan}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == false
jsonpath "$.article.favoritesCount" == 1

GET {{host}}/api/articles/{{slug}}
Authorization: Token {{fan2}}
HTTP 200
[Asserts]
jsonpath "$.article.favorited" == true
jsonpath "$.article.favoritesCount" == 1
