# workflow-contract

Checks the caller repository's workflows against wooto's hardening contract
(for example `actions/checkout` must set `persist-credentials: false`). It is
run by the reusable `workflow-lint` workflow; use that instead of calling this
action directly.
