# AngelList work settings. GOBIN and its PATH entry are set in ~/.zshrc.

# AngelList Go modules (the `al` CLI and others) live in private repos. Without
# this, `go install` and `go get` check them against the public checksum
# server, get a 404 and fail with "verifying module". With it, Go fetches them
# directly over git, which authenticates through the gh credential helper in
# ~/.gitconfig.
export GOPRIVATE="github.com/angellist/*"
