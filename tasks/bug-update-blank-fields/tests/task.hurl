# Hidden checks for bug-update-blank-fields.
POST {{host}}/api/users
{"user": {"username": "bf_{{uid}}", "email": "bf_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Full piece {{uid}}", "description": "a summary", "body": "the text"}}
HTTP 201
[Captures]
slug: jsonpath "$.article.slug"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"description": ""}}
HTTP 422
[Asserts]
jsonpath "$.errors.description[0]" == "can't be blank"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"body": ""}}
HTTP 422
[Asserts]
jsonpath "$.errors.body[0]" == "can't be blank"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"title": ""}}
HTTP 422
[Asserts]
jsonpath "$.errors.title[0]" == "can't be blank"

# Whitespace only counts as blank.
PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"description": "   "}}
HTTP 422
[Asserts]
jsonpath "$.errors.description[0]" == "can't be blank"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"body": " \n\t "}}
HTTP 422
[Asserts]
jsonpath "$.errors.body[0]" == "can't be blank"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"title": "        "}}
HTTP 422
[Asserts]
jsonpath "$.errors.title[0]" == "can't be blank"

GET {{host}}/api/articles/{{slug}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "Full piece {{uid}}"
jsonpath "$.article.description" == "a summary"
jsonpath "$.article.body" == "the text"

# Real edits still work, and the length rule stays.
PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"title": "abc"}}
HTTP 422
[Asserts]
jsonpath "$.errors.title[0]" == "is too short (minimum is 4 characters)"

PUT {{host}}/api/articles/{{slug}}
Authorization: Token {{token}}
{"article": {"description": "  a new summary  "}}
HTTP 200
[Asserts]
jsonpath "$.article.title" == "Full piece {{uid}}"
