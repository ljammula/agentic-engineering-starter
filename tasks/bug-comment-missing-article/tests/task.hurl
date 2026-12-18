# Hidden checks for bug-comment-missing-article.
POST {{host}}/api/users
{"user": {"username": "ca_{{uid}}", "email": "ca_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

# No such article.
POST {{host}}/api/articles/no-such-{{uid}}/comments
Authorization: Token {{token}}
{"comment": {"body": "into the void"}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

GET {{host}}/api/articles/no-such-{{uid}}/comments
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

# An article that exists, then is deleted.
POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Short lived {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{token}}
{"comment": {"body": "first"}}
HTTP 201
[Captures]
cid: jsonpath "$.comment.id"

GET {{host}}/api/articles/{{slug}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments" count == 1

DELETE {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
HTTP 204

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{token}}
{"comment": {"body": "too late"}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

GET {{host}}/api/articles/{{slug}}/comments
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

DELETE {{host}}/api/articles/{{slug}}/comments/{{cid}}
Authorization: Token {{token}}
HTTP 404
[Asserts]
jsonpath "$.errors.article[0]" == "not found"

# Nothing was stored against a missing article: a new article's list starts empty.
POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Fresh one {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug2: jsonpath "$.article.slug"

GET {{host}}/api/articles/{{slug2}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments" count == 0
