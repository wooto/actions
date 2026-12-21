# slack-notify

Use once after the final job on a runner with Bash and Python 3. Give the bot
chat:write and invite it to the channel. Pass the secret only on trusted events.

```yaml
- uses: wooto/actions/slack-notify@v2
  if: "!cancelled() && github.event_name == 'push' && github.ref == 'refs/heads/main'"
  continue-on-error: true
  with:
    token: ${{ secrets.SLACK_BOT_TOKEN }}
    channel: C123456
    status: ${{ job.status }}
    target: server (production)
```

The optional target defaults to the workflow name. Only success and failure
send a message. An empty token skips delivery. Delivery errors are nonfatal.
The second line links to the PR or commit and the run. Without a push subject
the actor is shown instead. Titles and subjects are limited to 120 characters.
