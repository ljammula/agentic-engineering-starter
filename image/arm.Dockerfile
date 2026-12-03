# A practice's "with" arm: the frozen app plus the practice's overlay files, folded into the one frozen commit
# so the workspace looks like a repo that always had them. Build context: practices/<concept>/overlay.
FROM agentic-engineering-starter-app:1
COPY . /app/
RUN git add -A && git commit -q --amend --no-edit
