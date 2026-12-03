# Hidden checks for article-search.
POST {{host}}/api/users
{"user": {"username": "s_{{uid}}", "email": "s_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
token: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "o_{{uid}}", "email": "o_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
other: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Gardening ZQX{{uid}} basics", "description": "soil", "body": "b", "tagList": ["g{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Cooking", "description": "about zqx{{uid}} pans", "body": "b", "tagList": ["c{{uid}}"]}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{other}}
{"article": {"title": "Other zQx{{uid}}", "description": "d", "body": "b"}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{token}}
{"article": {"title": "Unrelated", "description": "nothing here", "body": "zqx{{uid}} only in body"}}
HTTP 201

# Title or description, any case; body does not count.
GET {{host}}/api/articles?q=ZqX{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles" count == 3

# Combines with author.
GET {{host}}/api/articles?q=zqx{{uid}}&author=s_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 2
jsonpath "$.articles[*].author.username" includes "s_{{uid}}"
jsonpath "$.articles[*].author.username" not includes "o_{{uid}}"

# Combines with tag.
GET {{host}}/api/articles?q=zqx{{uid}}&tag=c{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1
jsonpath "$.articles[0].title" == "Cooking"

# Count is before limit and offset.
GET {{host}}/api/articles?q=zqx{{uid}}&limit=1&offset=1
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles" count == 1

# No match.
GET {{host}}/api/articles?q=nomatch{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 0
jsonpath "$.articles" count == 0

# Empty q changes nothing.
GET {{host}}/api/articles?q=&author=s_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
