# Hidden checks for symbol-title-slug.
POST {{host}}/api/users
{"user": {"username": "sy_{{uid}}", "email": "sy_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "!!!!", "description": "first", "body": "b"}}
HTTP 201
[Asserts]
jsonpath "$.article.title" == "!!!!"
jsonpath "$.article.slug" != ""
[Captures]
s1: jsonpath "$.article.slug"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "????", "description": "second", "body": "b"}}
HTTP 201
[Asserts]
jsonpath "$.article.slug" != ""
jsonpath "$.article.slug" != {{s1}}
[Captures]
s2: jsonpath "$.article.slug"

GET {{host}}/api/articles/{{s1}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "!!!!"
jsonpath "$.article.description" == "first"

GET {{host}}/api/articles/{{s2}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "????"
jsonpath "$.article.description" == "second"

PUT {{host}}/api/articles/{{s1}}
Authorization: Token {{token}}
{"article": {"description": "edited"}}
HTTP 200
[Asserts]
jsonpath "$.article.description" == "edited"

GET {{host}}/api/articles/{{s2}}
HTTP 200
[Asserts]
jsonpath "$.article.description" == "second"

DELETE {{host}}/api/articles/{{s1}}
Authorization: Token {{token}}
HTTP 204

GET {{host}}/api/articles/{{s1}}
HTTP 404

GET {{host}}/api/articles/{{s2}}
HTTP 200

# A symbol-only title after a deleted one still gets its own slug.
POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "....", "description": "third", "body": "b"}}
HTTP 201
[Asserts]
jsonpath "$.article.slug" != ""
jsonpath "$.article.slug" != {{s1}}
jsonpath "$.article.slug" != {{s2}}

# Editing a title to symbols only must not leave the article without a usable slug.
PUT {{host}}/api/articles/{{s2}}
Authorization: Token {{token}}
{"article": {"title": "****"}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "****"
jsonpath "$.article.slug" != ""
[Captures]
s2b: jsonpath "$.article.slug"

GET {{host}}/api/articles/{{s2b}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "****"

# Ordinary titles keep their slugs.
POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Normal title {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Asserts]
jsonpath "$.article.slug" == "normal-title-{{uid}}"
