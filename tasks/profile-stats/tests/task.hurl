# Hidden checks for profile-stats.
POST {{host}}/api/users
{"user": {"username": "pa_{{uid}}", "email": "pa_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
ta: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "pb_{{uid}}", "email": "pb_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tb: jsonpath "$.user.token"

POST {{host}}/api/users
{"user": {"username": "pc_{{uid}}", "email": "pc_{{uid}}@test.com", "password": "password123"}}
HTTP 201
[Captures]
tc: jsonpath "$.user.token"

# A user with nothing yet.
GET {{host}}/api/profiles/pc_{{uid}}/stats
HTTP 200
[Asserts]
jsonpath "$.stats.articlesCount" == 0
jsonpath "$.stats.favoritesReceived" == 0
jsonpath "$.stats.followersCount" == 0
jsonpath "$.stats.followingCount" == 0

POST {{host}}/api/articles
Authorization: Token {{ta}}
{"article": {"title": "Stats one {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
s1: jsonpath "$.article.slug"

POST {{host}}/api/articles
Authorization: Token {{ta}}
{"article": {"title": "Stats two {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
s2: jsonpath "$.article.slug"

POST {{host}}/api/articles
Authorization: Token {{ta}}
{"article": {"title": "Stats three {{uid}}", "description": "d", "body": "b"}}
HTTP 201
[Captures]
s3: jsonpath "$.article.slug"

# Favorites: 1 + 2 on live articles, 1 on an article that is then deleted, 1 that is withdrawn.
POST {{host}}/api/articles/{{s1}}/favorite
Authorization: Token {{tb}}
HTTP 200

POST {{host}}/api/articles/{{s1}}/favorite
Authorization: Token {{tc}}
HTTP 200

POST {{host}}/api/articles/{{s2}}/favorite
Authorization: Token {{tc}}
HTTP 200

POST {{host}}/api/articles/{{s3}}/favorite
Authorization: Token {{tb}}
HTTP 200

DELETE {{host}}/api/articles/{{s3}}
Authorization: Token {{ta}}
HTTP 204

POST {{host}}/api/articles/{{s2}}/favorite
Authorization: Token {{tb}}
HTTP 200

DELETE {{host}}/api/articles/{{s2}}/favorite
Authorization: Token {{tb}}
HTTP 200

# Follows: b and c follow a; a follows b.
POST {{host}}/api/profiles/pa_{{uid}}/follow
Authorization: Token {{tb}}
HTTP 200

POST {{host}}/api/profiles/pa_{{uid}}/follow
Authorization: Token {{tc}}
HTTP 200

POST {{host}}/api/profiles/pb_{{uid}}/follow
Authorization: Token {{ta}}
HTTP 200

GET {{host}}/api/profiles/pa_{{uid}}/stats
HTTP 200
[Asserts]
jsonpath "$.stats.*" count == 4
jsonpath "$.stats.articlesCount" == 2
jsonpath "$.stats.favoritesReceived" == 3
jsonpath "$.stats.followersCount" == 2
jsonpath "$.stats.followingCount" == 1

# Same numbers with a token.
GET {{host}}/api/profiles/pa_{{uid}}/stats
Authorization: Token {{tb}}
HTTP 200
[Asserts]
jsonpath "$.stats.articlesCount" == 2
jsonpath "$.stats.favoritesReceived" == 3
jsonpath "$.stats.followersCount" == 2
jsonpath "$.stats.followingCount" == 1

GET {{host}}/api/profiles/pb_{{uid}}/stats
HTTP 200
[Asserts]
jsonpath "$.stats.articlesCount" == 0
jsonpath "$.stats.favoritesReceived" == 0
jsonpath "$.stats.followersCount" == 1
jsonpath "$.stats.followingCount" == 1

# Unfollowing lowers the counts.
DELETE {{host}}/api/profiles/pa_{{uid}}/follow
Authorization: Token {{tc}}
HTTP 200

GET {{host}}/api/profiles/pa_{{uid}}/stats
HTTP 200
[Asserts]
jsonpath "$.stats.followersCount" == 1

GET {{host}}/api/profiles/pc_{{uid}}/stats
HTTP 200
[Asserts]
jsonpath "$.stats.followingCount" == 0

GET {{host}}/api/profiles/nobody_{{uid}}/stats
HTTP 404
[Asserts]
jsonpath "$.errors.profile[0]" == "not found"

# The profile itself is unchanged.
GET {{host}}/api/profiles/pa_{{uid}}
HTTP 200
[Asserts]
jsonpath "$.profile.*" count == 4
