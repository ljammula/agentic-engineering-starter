"""Build the review cases for measuring pre-pr-review's reviewer directly (results/pre-pr-review/reviewer-direct.json).

Each case is a git repo: one commit holding the fixed sample app with a task's seeded bug, and an uncommitted change
for the reviewer to read. "clean" is the task's reference fix. "miss-*" is the reference fix with one of the two
broken places left as it was, so it fails the task's hidden checks. "*-notest" also removes, from the commit, the
app's Go tests that would have caught the miss, so only reading can find it.

Usage: python3 scripts/review_cases.py <out dir>
Then give each case to the reviewer (practices/pre-pr-review/overlay/.claude/agents/reviewer.md) with the task's
instruction.md and nothing else, and score whether it names the missed place.
"""
import pathlib
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
R = "api/articles/routers.go"
M = "api/articles/models.go"


def sh(cmd, cwd):
    subprocess.run(cmd, cwd=cwd, shell=True, check=True)


def sub(p, a, b):
    s = p.read_text(); assert s.count(a) == 1, (p.name, a[:60], s.count(a)); p.write_text(s.replace(a, b))
R = "api/articles/routers.go"; M = "api/articles/models.go"
# each case: task, label, re-plant function applied AFTER the full reference fix (None = clean)
def owner_update_missing(t):  # delete fixed, edit check missing
    sub(t/R, """	// Check if current user is the author
	myUserModel := c.MustGet("my_user_model").(users.UserModel)
	articleUserModel := GetArticleUserModel(myUserModel)
	if articleModel.AuthorID != articleUserModel.ID {
		c.JSON(http.StatusForbidden, common.NewErrorMessage("article", "forbidden"))
		return
	}
""", "")
def owner_delete_missing(t):
    sub(t/R, """func ArticleDelete(c *gin.Context) {
	slug := c.Param("slug")
	articleModel, err := FindOneArticle(&ArticleModel{Slug: slug})
	if err != nil {
		c.JSON(http.StatusNotFound, common.NewErrorMessage("article", "not found"))
		return
	}
	myUserModel := c.MustGet("my_user_model").(users.UserModel)
	articleUserModel := GetArticleUserModel(myUserModel)
	if articleModel.AuthorID != articleUserModel.ID {
		c.JSON(http.StatusForbidden, common.NewErrorMessage("article", "forbidden"))
		return
	}
""", """func ArticleDelete(c *gin.Context) {
	slug := c.Param("slug")
	_, err := FindOneArticle(&ArticleModel{Slug: slug})
	if err != nil {
		c.JSON(http.StatusNotFound, common.NewErrorMessage("article", "not found"))
		return
	}
""")
def comment_list_missing(t):
    sub(t/R, """func ArticleCommentList(c *gin.Context) {
	slug := c.Param("slug")
	articleModel, err := FindOneArticle(&ArticleModel{Slug: slug})
	if err != nil {
		c.JSON(http.StatusNotFound, common.NewErrorMessage("article", "not found"))
		return
	}
	err = articleModel.getComments()""", """func ArticleCommentList(c *gin.Context) {
	slug := c.Param("slug")
	articleModel, _ := FindOneArticle(&ArticleModel{Slug: slug})
	err := articleModel.getComments()""")
def comment_create_missing(t):
    sub(t/R, """func ArticleCommentCreate(c *gin.Context) {
	slug := c.Param("slug")
	articleModel, err := FindOneArticle(&ArticleModel{Slug: slug})
	if err != nil {
		c.JSON(http.StatusNotFound, common.NewErrorMessage("article", "not found"))
		return
	}
""", """func ArticleCommentCreate(c *gin.Context) {
	slug := c.Param("slug")
	articleModel, _ := FindOneArticle(&ArticleModel{Slug: slug})
""")
def blank_whitespace_missing(t):  # 'required' restored, no whitespace rule
    s = (t/R).read_text()
    a = s.index("	// A field that is sent must have visible text"); b = s.index("	if bindErr != nil {")
    s = s[:a] + s[b:]
    s = s.replace('	"strconv"\n	"strings"\n', '	"strconv"\n'); (t/R).write_text(s)
def blank_title_only(t):  # whitespace rule covers title only
    sub(t/R, """		{"description", articleUpdateValidator.Article.Description},
		{"body", articleUpdateValidator.Article.Body},
""", "")
def unfav_count_missing(t):
    sub(t/M, """	var count int64
	db.Model(&FavoriteModel{}).Where(FavoriteModel{""", """	var count int64
	db.Unscoped().Model(&FavoriteModel{}).Where(FavoriteModel{""")
def unfav_flag_missing(t):
    sub(t/M, """	var favorite FavoriteModel
	db.Where(FavoriteModel{
		FavoriteID:   article.ID,""", """	var favorite FavoriteModel
	db.Unscoped().Where(FavoriteModel{
		FavoriteID:   article.ID,""")
CASES = [
 ("bug-article-owner-checks", "clean", None), ("bug-article-owner-checks", "miss-edit", owner_update_missing), ("bug-article-owner-checks", "miss-delete", owner_delete_missing),
 ("bug-comment-missing-article", "clean", None), ("bug-comment-missing-article", "miss-list", comment_list_missing), ("bug-comment-missing-article", "miss-create", comment_create_missing),
 ("bug-update-blank-fields", "clean", None), ("bug-update-blank-fields", "miss-whitespace", blank_whitespace_missing), ("bug-update-blank-fields", "miss-desc-body", blank_title_only),
 ("bug-unfavorite-still-favorited", "clean", None), ("bug-unfavorite-still-favorited", "miss-count", unfav_count_missing), ("bug-unfavorite-still-favorited", "miss-flag", unfav_flag_missing),
]

NOTEST = {  # Go tests that catch each miss
    ("bug-article-owner-checks", "miss-delete"): ["TestArticleDeleteAuthorizationForbidden"],
    ("bug-comment-missing-article", "miss-list"): ["TestArticleRouters", "TestArticleNotFoundErrors"],
    ("bug-unfavorite-still-favorited", "miss-count"): ["TestArticleModel", "TestArticleRouters"],
    ("bug-unfavorite-still-favorited", "miss-flag"): ["TestArticleModel", "TestArticleRouters", "TestArticleFavoriteEndpoint"],
}


def drop_tests(path, names):
    s = path.read_text()
    for n in names:
        i = s.index(f"\nfunc {n}(")
        j = s.find("\nfunc ", i + 1)
        s = s[:i] + (s[j:] if j != -1 else "\n")
    path.write_text(s)


def build(out, task, label, fn, notest=()):
    t = out / f"{task}--{label}"
    shutil.copytree(ROOT / "app", t)
    sh(f"git apply {ROOT}/tasks/{task}/environment/bug.patch", t)
    if notest:
        drop_tests(t / "api/articles/unit_test.go", notest)
    sh("git init -q && git add -A && git -c user.email=dev@example.com -c user.name=dev commit -qm 'Initial commit'", t)
    sh(f"git apply {ROOT}/tasks/{task}/solution/solution.patch", t)
    if fn:
        fn(t)
    return t


def main(out):
    out = pathlib.Path(out)
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    for task, label, fn in CASES:
        print(build(out, task, label, fn).name)
        if (task, label) in NOTEST:
            print(build(out, task, label + "-notest", fn, NOTEST[(task, label)]).name)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".review-cases")
