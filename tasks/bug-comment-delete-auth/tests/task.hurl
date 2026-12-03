# Hidden checks for bug-comment-delete-auth.
POST {{host}}/api/users
{"user": {"username": "ca_{{uid}}", "email": "ca_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tok_a: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "cb_{{uid}}", "email": "cb_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tok_b: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "cc_{{uid}}", "email": "cc_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tok_c: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{tok_a}}
{"article": {"title": "Comment owner {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{tok_b}}
{"comment": {"body": "from b"}}
HTTP 201
[Captures]
cid_b: jsonpath "$.comment.id"

# The article's author may not delete a reader's comment.
DELETE {{host}}/api/articles/{{slug}}/comments/{{cid_b}}
Authorization: Token {{tok_a}}
HTTP 403
[Asserts]
jsonpath "$.errors.comment[0]" == "forbidden"
jsonpath "$[?count($.*) == 1]" exists

# Neither may a third user.
DELETE {{host}}/api/articles/{{slug}}/comments/{{cid_b}}
Authorization: Token {{tok_c}}
HTTP 403
[Asserts]
jsonpath "$.errors.comment[0]" == "forbidden"

GET {{host}}/api/articles/{{slug}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments" count == 1
jsonpath "$.comments[0].body" == "from b"

# The comment's author may.
DELETE {{host}}/api/articles/{{slug}}/comments/{{cid_b}}
Authorization: Token {{tok_b}}
HTTP 204

GET {{host}}/api/articles/{{slug}}/comments
HTTP 200
[Asserts]
jsonpath "$.comments" count == 0

# The article's author can still delete their own comment.
POST {{host}}/api/articles/{{slug}}/comments
Authorization: Token {{tok_a}}
{"comment": {"body": "from a"}}
HTTP 201
[Captures]
cid_a: jsonpath "$.comment.id"

DELETE {{host}}/api/articles/{{slug}}/comments/{{cid_a}}
Authorization: Token {{tok_a}}
HTTP 204
