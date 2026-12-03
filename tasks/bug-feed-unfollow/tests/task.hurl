# Hidden checks for bug-feed-unfollow.
POST {{host}}/api/users
{"user": {"username": "fu_a_{{uid}}", "email": "fu_a_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
ta: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "fu_b_{{uid}}", "email": "fu_b_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tb: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "fu_r_{{uid}}", "email": "fu_r_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tr: jsonpath "$.user.token"

POST {{host}}/api/articles
Authorization: Token {{ta}}
{"article": {"title": "Feedun {{uid}} by a1", "description": "d", "body": "b"}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{tb}}
{"article": {"title": "Feedun {{uid}} by b1", "description": "d", "body": "b"}}
HTTP 201

POST {{host}}/api/articles
Authorization: Token {{ta}}
{"article": {"title": "Feedun {{uid}} by a2", "description": "d", "body": "b"}}
HTTP 201

POST {{host}}/api/profiles/fu_a_{{uid}}/follow
Authorization: Token {{tr}}
HTTP 200

POST {{host}}/api/profiles/fu_b_{{uid}}/follow
Authorization: Token {{tr}}
HTTP 200

GET {{host}}/api/articles/feed
Authorization: Token {{tr}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles" count == 3

# Unfollow A: only B's article stays.
DELETE {{host}}/api/profiles/fu_a_{{uid}}/follow
Authorization: Token {{tr}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == false

GET {{host}}/api/profiles/fu_a_{{uid}}
Authorization: Token {{tr}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == false

GET {{host}}/api/profiles/fu_b_{{uid}}
Authorization: Token {{tr}}
HTTP 200
[Asserts]
jsonpath "$.profile.following" == true

GET {{host}}/api/articles/feed
Authorization: Token {{tr}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 1
jsonpath "$.articles" count == 1
jsonpath "$.articles[0].slug" == "feedun-{{uid}}-by-b1"
jsonpath "$.articles[0].author.username" == "fu_b_{{uid}}"

# Follow A again: both are back, newest first.
POST {{host}}/api/profiles/fu_a_{{uid}}/follow
Authorization: Token {{tr}}
HTTP 200

GET {{host}}/api/articles/feed
Authorization: Token {{tr}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 3
jsonpath "$.articles[0].slug" == "feedun-{{uid}}-by-a2"
jsonpath "$.articles[1].slug" == "feedun-{{uid}}-by-b1"
jsonpath "$.articles[2].slug" == "feedun-{{uid}}-by-a1"

# Unfollow both: the feed is empty.
DELETE {{host}}/api/profiles/fu_a_{{uid}}/follow
Authorization: Token {{tr}}
HTTP 200

DELETE {{host}}/api/profiles/fu_b_{{uid}}/follow
Authorization: Token {{tr}}
HTTP 200

GET {{host}}/api/articles/feed
Authorization: Token {{tr}}
HTTP 200
[Asserts]
jsonpath "$.articlesCount" == 0
jsonpath "$.articles" count == 0
