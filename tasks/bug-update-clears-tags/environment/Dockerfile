FROM agentic-engineering-starter-app:1
COPY bug.patch /tmp/bug.patch
RUN git apply /tmp/bug.patch && rm /tmp/bug.patch && git add -A && git commit -q --amend --no-edit
