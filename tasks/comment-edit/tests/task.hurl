# Hidden checks for comment-edit.
POST {{host}}/api/users
{"user": {"username": "ca_{{uid}}", "email": "ca_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
author: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "cb_{{uid}}", "email": "cb_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
other: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{author}}
{"article": {"title": "Comment edit one {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

POST {{host}}/api/articles
Authorization: Token {{author}}
{"article": {"title": "Comment edit two {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug2: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{author}}
{"comment": {"body": "first draft"}}
HTTP 201
[Captures]
cid: jsonpath "$.comment.id"
created: jsonpath "$.comment.createdAt"

# The author edits; updatedAt moves, the rest stays.
PUT {{host}}/api/articles/{{slug}}/comments/{{cid}}
Authorization: Token {{author}}
[Options]
delay: 1200ms
{"comment": {"body": "second draft"}}
HTTP 200
[Asserts]
jsonpath "$.comment.id" == {{cid}}
jsonpath "$.comment.body" == "second draft"
jsonpath "$.comment.createdAt" == "{{created}}"
jsonpath "$.comment.updatedAt" != "{{created}}"
jsonpath "$.comment.updatedAt" > "{{created}}"
jsonpath "$.comment.author.username" == "ca_{{uid}}"
jsonpath "$.comment.author.following" == false

# The edit is stored.
GET {{host}}/api/articles/{{slug}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments" count == 1
jsonpath "$.comments[0].body" == "second draft"

# No token.
PUT {{host}}/api/articles/{{slug}}/comments/{{cid}}
{"comment": {"body": "anon"}}
HTTP 401

# Not the author.
PUT {{host}}/api/articles/{{slug}}/comments/{{cid}}
Authorization: Token {{other}}
{"comment": {"body": "hijack"}}
HTTP 403
[Asserts]
jsonpath "$.errors.comment[0]" == "forbidden"

GET {{host}}/api/articles/{{slug}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments[0].body" == "second draft"

# Unknown comment.
PUT {{host}}/api/articles/{{slug}}/comments/999999
Authorization: Token {{author}}
{"comment": {"body": "x"}}
HTTP 404

# Unknown article.
PUT {{host}}/api/articles/no-such-article-{{uid}}/comments/{{cid}}
Authorization: Token {{author}}
{"comment": {"body": "x"}}
HTTP 404

# The comment belongs to another article.
PUT {{host}}/api/articles/{{slug2}}/comments/{{cid}}
Authorization: Token {{author}}
{"comment": {"body": "x"}}
HTTP 404

# Missing or empty body.
PUT {{host}}/api/articles/{{slug}}/comments/{{cid}}
Authorization: Token {{author}}
{"comment": {}}
HTTP 422
[Asserts]
jsonpath "$.errors.body" exists

PUT {{host}}/api/articles/{{slug}}/comments/{{cid}}
Authorization: Token {{author}}
{"comment": {"body": ""}}
HTTP 422
[Asserts]
jsonpath "$.errors.body" exists

GET {{host}}/api/articles/{{slug}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments[0].body" == "second draft"
