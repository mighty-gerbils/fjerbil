# fjerb

## NAME

fjerb - work with a Forgejo from the command line

## SYNOPSIS

`fjerb [--host HOST] [--cwd DIR] [--style fancy|minimal] COMMAND [ARGUMENTS]`

`fjerb COMMAND --help`

## DESCRIPTION

**fjerb** does on the command line what you would otherwise do on the web pages of a [Forgejo](https://forgejo.org), such as Codeberg: repositories, issues, pull requests, releases, wikis, organizations and more.

It is a child of **fj**, the program of [forgejo-cli](https://codeberg.org/forgejo-contrib/forgejo-cli). It has every command and option of fj 0.7.0, with the same meaning, and shares its files, so who knows fj knows fjerb. What fj lacks is added here. In this manual such additions say *Not in fj*.

Most commands are about a repository. Inside a clone fjerb finds out which one by itself; see [Which repository](#which-repository).

## GETTING STARTED

Sign in, with your browser:

    fjerb --host codeberg.org auth login

If the Forgejo doesn't know fjerb, make a token in its settings, under Applications, and type it when asked:

    fjerb --host forge.example.org auth add-token

Then, inside a clone:

    fjerb repo view
    fjerb issue search
    fjerb issue create "It doesn't start" --body "Since yesterday."
    fjerb pr checkout 12

A branch of yours becomes a pull request, with its title and text from the commits:

    git push -u origin my-branch
    fjerb pr create --autofill

And anywhere, by name:

    fjerb repo clone codeberg.org/forgejo-contrib/forgejo-cli

## OPTIONS

These are for every command, except that `--style` comes before it.

`-H, --host <HOST>`
:   The Forgejo to talk to: `codeberg.org`, or an address such as `http://localhost:3000`.

`-C, --cwd <CWD>`
:   Run as if started in this directory.

`--style <STYLE>`
:   `fancy`, with colors and special characters, or `minimal`, without. When the output isn't a terminal it's always minimal.

`-h, --help`
:   Print help about the command. `--help` often says more than `-h`.

## WHICH REPOSITORY

A repository is written `OWNER/NAME`, or `HOST/OWNER/NAME` when the host isn't clear. An issue is a number, or `OWNER/NAME#NUMBER`. A pull request is a number too; `^NUMBER` is one of the repository that this one was forked from.

Without a name, it's the repository of the git remote that belongs to the clone you are in:

1. the one given with `--remote`;
2. the only one, if there is one;
3. the one that the checked-out branch follows;
4. the first one on the host given with `--host`;
5. `origin`, when no branch is checked out, as always in a clone that `jj` works with. (`fj` stops there.)

To use another one always, in this clone: `fjerb config set remote upstream`.

The host is, in turn: the one in the repository's name, `--host`, that of the remote, and `FJ_FALLBACK_HOST`.

Many commands for pull requests need no number: they take the pull request of the branch that is checked out.

## TEXT AND THE EDITOR

Where a command needs a text and none is given, your editor opens: that of git's setting `core.editor`, or `EDITOR`. A text can also come from a file, with `--body-file`; `-` is standard input.

## SCRIPTS AND JSON

*Not in fj.* Two things help scripts: `--json`, and [`api`](#api).

With `--json` a command prints what Forgejo answered as JSON, and nothing else, on standard output. Messages and questions go to standard error. Commands that show something have it, and so do those that make or change something: they give the new state.

    fjerb issue search --all --json | jq -r '.[] | "\(.number) \(.title)"'
    n=$(fjerb pr create --autofill --json | jq .number)
    fjerb pr status 12 --wait --json | jq -r '.statuses[] | select(.status != "success") | .context'

What the fields are called is up to Forgejo: its API is described at `/api/swagger` on each server. A list is a list, also when there is nothing in it, and pages work as they do without `--json`. Three have a form of their own: `pr status` gives an object with `pull_request` and `statuses`, `pr review list --comments` puts the comments of each review in `comments`, and `version` gives `version`, `fj` and `user_agent`.

For everything that has no command there is `fjerb api`. It signs in as the other commands do:

    fjerb api '/repos/{owner}/{repo}/branches' --all
    fjerb api '/repos/{owner}/{repo}/branches' -f new_branch_name=fix -f old_ref_name=main
    fjerb api '/repos/{owner}/{repo}/topics' -X PUT -j 'topics=["scheme","git"]'
    fjerb api /notifications/new

The answer comes out to the byte as the server sent it; only on a terminal, and with `--all`, JSON is laid out anew. When the server says no, its answer still goes to standard output, the reason to standard error, and the exit status is 1.

`--all` asks for page after page, 50 things at a time unless the address says `limit=`, and gives one list. When a page is an object with a list in it, it gives such an object with the whole list.

The token goes only to the host it belongs to, also when the server refers to another one.

## RUNS OF ACTIONS

*Not in fj.* `actions runs` shows what Forgejo Actions did, and `actions artifacts` gets the files it made. After a push, inside the clone:

    fjerb actions runs view --wait
    fjerb actions runs logs --failed

A run is named by the number that the web page shows. Without a number it's the newest one of the branch that is checked out or, with `--repo`, of the repository.

With `view --wait` and `logs --follow` the exit status is 1 when the run didn't succeed, so a script can go on from there:

    fjerb actions runs view --wait && fjerb pr merge

`actions dispatch` can wait for the run that it starts, too:

    fjerb actions dispatch deploy.yml main --wait

Logs come without the time in front of each line; `--time` keeps it. Jobs that run at the same time are followed one after the other.

`runs rerun` runs all of it again, and with `--failed` only the jobs that failed or were cancelled:

    fjerb actions runs rerun --failed

`runs cancel` stops a run. `artifacts list` shows the files that a run left behind, and `artifacts download NAME` gets one as a ZIP file.

Forgejo 16 doesn't tell the steps of a job and can't run one again; that needs Forgejo 17.

Runners, variables and secrets belong to a repository, or with `--org` to an organisation, or with `--mine` to you and all of your repositories:

    fjerb actions runners add builder --org mighty-gerbils
    fjerb actions variables list --mine
    fjerb actions secrets create TOKEN abc --org mighty-gerbils

`runners add` prints a uuid and a token, which go into the runner's configuration. `runners list --all` has every runner that works for the repository, wherever it belongs.

When a job doesn't start, `runners jobs` says why: no runner has the labels that it wants, or those that do are offline or at work. `--labels` shows only what a runner with these labels could do:

    fjerb actions runners jobs
    fjerb actions runners jobs --org mighty-gerbils --labels docker,arm64

`admin runners jobs` has those of the whole forge. A job that waits for another job isn't in the list.

A check of your own, from a script or another CI, goes to a commit with `repo set-check main lint success`, and `repo checks` shows all that a commit has.

## RELEASES

*Not in fj.* Files of a release, several at once:

    fjerb release download --pattern '*.tar.gz' --dir downloads
    fjerb release download v1.0
    fjerb release replace v1.0 program SHA256SUMS

`release download` takes the latest release if you don't name one, and all of its files if you give no pattern. It writes nothing when one of the files is there already, unless you give `--force`. `release replace` uploads the new file before it deletes the old one.

## PULL REQUESTS

*Not in fj.* From commits to a merged pull request, on a branch of your own:

    fjerb pr create "Say which file is missing"
    fjerb pr create --push --update
    fjerb pr overview
    fjerb pr merge --auto

`pr create` pushes a branch that was never pushed, and lets it follow the one on the server. When there is more to push later it says so, and `--push` does it. With `--update` a pull request that is there already gets the title and body that you give; without either it stays as it is. On a terminal it asks for a title that you left out.

`pr overview` shows every open pull request with its checks and reviews, and whether it can be merged. `pr update` brings what is new in the base into the branch, and `pr reopen` and `issue reopen` undo `close`.

`pr merge --auto` merges as soon as the checks have passed that the protection of the base branch requires, and `--cancel-auto` takes that back. When the branch requires none, Forgejo merges after the first check that passes, even if others still run: `--auto` warns about that. With `--head-commit` it only merges what you have looked at.

To go on with somebody's pull request, `pr checkout 12 --track` gives the branch its own name and lets `git pull` and `git push` go there, also when it's in a fork. If you have a branch of that name with other commits, it's left alone.

## REVIEWS

*Not in fj*, but for `list` and `request`. `pr review` with a verdict sends a review; inside the clone the pull request of the branch that is checked out needs no number:

    fjerb pr review 12 approve
    fjerb pr review 12 request-changes --body "The error is swallowed" \
        --line "src/main.ss:40:This can fail" --line "src/main.ss:52-55:And so can these"
    fjerb pr review 12 comment --line "src/main.ss:^17:Why was this removed?"

A line is counted as in the new file, and with `^` as in the old one. It has to be a line that `pr view diff` shows, because Forgejo accepts any other and then shows the comment nowhere. When something is wrong with a line, nothing is sent.

`dismiss` takes away the weight of somebody's review and `undismiss` gives it back: both take the name of the reviewer. `unrequest` takes back a `request`.

    fjerb pr review 12 dismiss ann --message "Fixed since"
    fjerb pr review 12 unrequest bob

A review can grow comment by comment before anybody sees it. `draft` collects them, without options shows them, and the next verdict sends all of them:

    fjerb pr review 12 draft --line "src/main.ss:40:This can fail"
    fjerb pr review 12 draft --line "src/util.ss:7:Is this still used?"
    fjerb pr review 12 draft
    fjerb pr review 12 request-changes --body "Two things"

`draft --rm` takes out one comment and `draft --discard` all of them. A review that you began on the web page and didn't send is the same draft.

## ISSUES

*Not in fj.* To Forgejo a pull request is an issue too, so all of these work with a pull request's number as well:

    fjerb issue search --everywhere --unassigned crash
    fjerb issue label 12 13 14 --add bug --rm new
    fjerb issue attach 12 screenshot.png
    fjerb issue react 12 heart
    fjerb issue due 12 2027-01-31
    fjerb issue time add 12 1h30m
    fjerb issue timeline 12
    fjerb issue pin 12 --position 1

`delete` deletes for good, so it asks first, unless you give `--yes`. `delete`, `attach` and `react` can also mean a comment: `--comment 0` is the first one.

`search --unblocked` leaves out what waits for another issue that is still open, as `issue depend` says. It can go together with `--unassigned`, to find something to work on.

`attachments` lists, renames and deletes attached files. `pinned` shows the pinned issues in their order. `subscribe` gives you notifications about an issue, and `subscribers` shows who subscribed.

`time start` and `time stop` work like a stopwatch and add the time in between. `time running` shows the ones that are running, in any repository.

`lock` and `unlock` need Forgejo 17 or later.

`search --unassigned` in one repository goes through all of its pages. With `--everywhere` it looks only at the page that it shows, unless you add `--all`.

## REPOSITORIES

*Not in fj.* Branches on the server, and who may do what with them:

    fjerb branch create fix-123 --from v1.2
    fjerb branch protect main --approvals 1 --check ci
    fjerb branch protections

`branch protect` makes a rule, or changes the one that is there: what you don't mention stays as it is. Without `--push` or `--push-user` a protected branch only changes by pull request. `tag protect 'v*' --user drew` lets only those users and teams make tags like that.

Who works on it, and what is connected to it:

    fjerb repo collaborators add ann --permission write
    fjerb repo teams add developers
    fjerb repo keys add "the build server" key.pub
    fjerb repo hooks add https://example.com/hook --event push --event release
    fjerb repo topics add scheme cli
    fjerb repo mirrors add https://example.com/copy.git --user drew --password-file token

Forgejo ignores events that it doesn't know. When it knows none of those that you gave, `hooks add` says so and adds nothing.

`repo sync` brings what is new in the original into a fork, if the branch has no commits of its own. `repo generate` makes a new repository from a template, with its files, labels and topics. `repo transfer` gives a repository away: it asks first, unless you give `--yes`, and the new owner may have to accept it with `repo accept-transfer`.

Without a clone at hand, `repo files` prints a file or lists a folder, and `repo commits` lists commits:

    fjerb repo files README.md -r drew/one --ref topic > README.md
    fjerb repo commits -r drew/one --path src

`repo write-file` changes a file there, or adds it, and `repo delete-file` deletes one. Each makes a commit:

    fjerb repo write-file README.md -r drew/one
    fjerb repo write-file data/list.txt --from list.txt --message "New list"
    fjerb repo delete-file old.txt --new-branch tidy

Without `--from` your editor opens with what the file says now. When somebody else changes the file in the meantime, the server refuses yours.

`repo hooks edit` changes a webhook and leaves the rest of it as it was. `--event` names all the events that it shall have, not only new ones.

`repo times` lists the time that was recorded on all issues and pull requests, with the sum. `--user`, `--since` and `--before` choose from it.

## WIKIS, PACKAGES, ORGANISATIONS

*Not in fj.* Pages of a wiki, without cloning it:

    fjerb wiki create "How to build" --body-file build.md
    fjerb wiki edit "How to build" --title Building
    fjerb wiki revisions Building

`wiki edit` opens your editor with what the page says now, unless you give a new text, or only a new title.

Packages are in no repository but belong to a user or an organisation, you if you name none with `--owner`:

    fjerb package list --owner mighty-gerbils
    fjerb package view generic program 1.0 -o mighty-gerbils

For organisations there are `org rename`, `org delete`, `org remove-member` and `org avatar`, and for yourself `user avatar` and `user blocked`.

An organisation can block somebody, as you can with `user block`. Whoever is a member stays one: `org remove-member` takes them out.

    fjerb org block mighty-gerbils bob
    fjerb org blocked mighty-gerbils
    fjerb org unblock mighty-gerbils bob

`org hooks` and `user hooks` are webhooks for all repositories of an organisation, or for all of yours. They work like `repo hooks`, but Forgejo can't send them a test message:

    fjerb org hooks add mighty-gerbils https://example.com/hook --event release
    fjerb org hooks edit mighty-gerbils 7 --off
    fjerb user hooks list

`user quota` and `org quota` show how much space is used, and the limits if the server names them: it can have one that it doesn't show. A full one refuses files of releases and pushes, too. `--files attachments`, `packages` or `artifacts` lists what takes up the space, the largest first:

    fjerb org quota mighty-gerbils --files attachments

`user applications` are your OAuth applications: programs that people sign in to with their account on this forge. `add` prints the client id and the secret, which isn't shown again:

    fjerb user applications add Shop --redirect https://shop.example.com/callback
    fjerb user applications edit 3 --name Store

Forgejo makes a new secret at every change, whatever it is, and the old one stops working at once. That's why `edit` asks first (`--yes` doesn't). A program that can't keep a secret, on people's own computers, is `--public` and needs none.

## ADMINISTRATION

*Not in fj.* For administrators of a forge; from elsewhere, name it with `-H`:

    fjerb admin users create ann --email ann@example.com
    fjerb admin users edit ann --lock
    fjerb admin tokens create ann backup --scope read:repository
    fjerb admin cron run update_mirrors

A new account gets a random password, which is printed, and has to be changed at the first sign-in. With `--password-stdin` you give one yourself. A password is never an option, since others can see the options of a running program.

`admin users delete` refuses while the account has repositories or organisations; `--purge` deletes those too. `admin runners` has the runners that work for every repository, `actions runners` those of one repository, of an organisation or your own. `admin unadopted` has folders that lie among the repositories on the server without being one.

An administrator can make a repository, an organisation or an SSH key for somebody else, with `--for` on the usual commands:

    fjerb repo create site --for ann --private
    fjerb org create builders --for ann
    fjerb user key upload ann.pub --for ann
    fjerb user key list --for ann

`admin hooks` are webhooks for all repositories of the forge, and work like `repo hooks`. With `--new-repos` a webhook isn't for all: each repository that is made from now on gets its own copy. Forgejo doesn't list those, so keep the number that `add` prints:

    fjerb admin hooks add https://example.com/hook --event repository
    fjerb admin hooks add https://example.com/ci --new-repos

`admin quota` says how much space people and organisations may use, on a server that has quotas turned on. A rule is a limit and what counts towards it, a group has rules, and people are in groups:

    fjerb admin quota rules create packages --limit 2GB --for assets:packages:all
    fjerb admin quota rules create code --limit 500MB --for git:all
    fjerb admin quota rules create files --limit unlimited --for assets:all
    fjerb admin quota groups create small --rule packages --rule code --rule files
    fjerb admin quota groups add-user small ann
    fjerb admin quota show ann

- Whoever is in a group may do only what a rule of their groups names. With `packages` alone, ann couldn't push any more. `add-user` and `show` say what nothing names.
- Within a group every rule has to allow it. Of several groups, one that allows it is enough.
- Whoever is in no group has the server's own limit, which it doesn't tell.
- `all` has everything in it, `git:all` has `repos:all` and `git:lfs`, and `assets:all` has files of issues and releases, artifacts, packages and wikis. A push is `git:all`, so a rule for `repos:all` doesn't allow it. Forgejo doesn't count the size of wikis yet.
- A kB is 1000 bytes, a KiB 1024.

## SETTINGS

*Not in fj.* `fjerb config` keeps settings where git has its own, in `~/.gitconfig` or in `.git/config` of one repository, under `fjerb`:

    fjerb config set --global host git.example.com
    fjerb config set remote upstream
    fjerb config set account bot
    fjerb config list

- `host`: with `--global` the server when nothing else says which. In one repository it goes before the servers of its remotes, as `-H` does.
- `remote`: the remote that a repository's commands are about.
- `account`: which of several accounts, see below. With `-H` for one server; with `--global` it needs that.
- `token-command`: a command whose first line is the token, such as one that asks a password manager. Only with `--global` and `-H`: it is never taken from a repository's own settings.

        fjerb config set -g -H git.example.com token-command "pass show forgejo"

For scripts and CI there is the environment: `FJERB_HOST` goes before the setting `host`, and before `FJ_FALLBACK_HOST`. `FJERB_TOKEN` is the token for the server in `FJERB_HOST`, and is sent to no other. `FJERB_ACCOUNT` chooses an account.

A server that wants a certificate from you gets the one of git's settings `http.sslCert` and `http.sslKey`, and `http.sslCAInfo` names authorities to trust. All three can be for one address, as in `http.https://git.example.com.sslCert`. They count for cloning, fetching and pushing over https, too.

## SIGNING IN

Besides `auth login`, which opens a browser, and `auth add-token`, there are, *not in fj*:

- `fjerb auth login --no-browser` prints an address for a browser on any computer, and asks where that ended up. For signing in over SSH.
- `fjerb auth create-token ann --scope read:repository --scope write:issue` asks for your password, which isn't kept, and makes an access token that may do only that. Without `--scope` it may do everything.

Several accounts on one server: `--add`, with any of these, keeps who is signed in already. `fjerb auth accounts` lists them, `fjerb auth switch bob` changes who is in use, and `fjerb auth logout git.example.com --account bob` signs one out. The others are in `accounts.json`, beside fj's `keys.json`, which has the one in use: fj knows only that one.

`fjerb auth setup-git` lets git use the same sign-ins for https addresses, so it doesn't ask for a password. It replaces git's other credential helpers for those servers, so that none of them writes the token down.

## DASHBOARD

*Not in fj.* What waits for you, in all repositories of a server at once:

    fjerb dashboard
    fjerb dashboard --owner mighty-gerbils

It shows the pull requests that wait for your review, repositories whose main branch has a check that failed, your own open pull requests with their checks and reviews, and the issues assigned to you. The last line says how many notifications are new. What there is none of is left out.

Of each kind it shows the 20 that changed last, and says how many more there are. For failing checks it looks at the 20 repositories of yours, or that you work on, that changed last. In a clone it asks the server that the clone came from. Elsewhere, name it with `-H`.

What your token may not read is left out, and the reason is said. For everything it needs `read:issue`, `read:repository`, `read:user` and `read:notification`.

## NOTIFICATIONS

*Not in fj.* What happened in the issues, pull requests and repositories that you follow:

    fjerb notifications list
    fjerb notifications view 42
    fjerb notifications read 42 43
    fjerb notifications read --all --repo drew/fjerbil

`list` shows what is new and what you have pinned, with `--all` also what you have read. `--since` and `--before` take a day, such as 2026-12-31. The number before a title is what the other commands want. It's not the number of the issue, and it stays the same when more happens there.

`view` shows the newest comment, or what the issue or pull request began with when there is none. It doesn't mark anything as read. `browse` opens the same place in your browser, and without a number the page with all notifications.

`read` marks as read, `unread` as new again, and `pin` keeps one in the list until you mark it as read. `read --all` leaves pinned ones alone.

`count` prints only a number, for a status bar or a prompt. In a clone all of these ask the server that the clone came from. Elsewhere, name it with `-H`.

## COMMANDS

What `[OPTIONS]` stands for is listed with each command, without those for all of them.

<!-- commands: made by tools/manual.py from the program's help; changes here are lost -->

## repo

Repositories: make, look at, clone, change and delete them.

`fjerb repo [OPTIONS] <COMMAND>`

### repo create

Create a new repository.

`fjerb repo create [OPTIONS] <REPO>`

`<REPO>`
:   The name of the new repository, without an owner: it's yours. `org repo create` makes one for an organization

`-d, --description <DESCRIPTION>`
:   What the repository is about, in a line

`-P, --private`
:   Only those who are given access can see it

`-r, --remote <REMOTE>`
:   Creates a new remote with the given name for the new repo

`-p, --push`
:   Pushes the current branch to the default branch on the new repo

    Implies `--remote=origin` (setting remote manually overrides this)

`-S, --ssh [<SSH>]`
:   Use SSH for the new remote instead of HTTP(S)

    [possible values: true, false]

`--for <FOR>`
:   For this account instead of yours. For administrators

    Not in fj.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo fork

Fork a repository onto your account.

`fjerb repo fork [OPTIONS] <REPO>`

`<REPO>`
:   The repository, as [HOST/]OWNER/NAME

`--name <NAME>`
:   A name for the fork, instead of the same one

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo migrate

Migrate or mirror an existing repository.

`fjerb repo migrate [OPTIONS] <REPO> <[OWNER]/NAME>`

`<REPO>`
:   URL of the repo to migrate

`<[OWNER]/NAME>`
:   The name of the new repository, with its owner in front when that isn't you

`-m, --mirror`
:   Whether to mirror the repo instead of migrating it

`-p, --private`
:   Whether the new migration should be private

`-i, --include <INCLUDE>`
:   Comma-separated list of items to include. Defaults to nothing but git data

    These are `lfs`, `wiki`, `issues`, `prs`, `milestones`, `labels`, and `releases`. You can use `all` to include everything.

`-L, --lfs-endpoint <LFS_ENDPOINT>`
:   The URL to fetch LFS files from

`-s, --service <SERVICE>`
:   The type of Git service the original repo is on. Defaults to `git`

    [possible values: git, github, gitlab, forgejo, gitea, gogs, onedev, gitbucket, codebase, pagure, bitbucket-dc]

`-t, --token`
:   If enabled, will read an access token in from stdin to use for fetching

    Mutually exclusive with `--login`

`-l, --login`
:   If enabled, will read a username and password from stdin to use for fetching

    Mutually exclusive with `--token`.

    This is not recommended, `--token` should be used instead whenever possible.

### repo view

View a repo's info.

`fjerb repo view [OPTIONS] [NAME]`

`[NAME]`
:   The repository, as [HOST/]OWNER/NAME

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo readme

View a repo's README.

`fjerb repo readme [OPTIONS] [NAME]`

`[NAME]`
:   The repository, as [HOST/]OWNER/NAME

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo clone

Clone a repo's code locally.

`fjerb repo clone [OPTIONS] <REPO> [PATH]`

`<REPO>`
:   The repository, as [HOST/]OWNER/NAME

`[PATH]`
:   The directory for it, instead of one with the repository's name

`-S, --ssh [<SSH>]`
:   Clone the repo over SSH instead of HTTP(S) [possible values: true, false]

`-I, --identity-file <IDENTITY_FILE>`
:   An SSH key file to use when cloning over SSH

### repo star

Add a star to a repo.

`fjerb repo star [OPTIONS] [REPO]`

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo unstar

Take away a star from a repo.

`fjerb repo unstar [OPTIONS] [REPO]`

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo star-status

Check your current starring status.

`fjerb repo star-status [OPTIONS] [REPO]`

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

`--list`
:   List all starred repos instead of checking status

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo watch

Subscribe to a repo.

`fjerb repo watch [OPTIONS] [REPO]`

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo unwatch

Unsubscribe from a repo.

`fjerb repo unwatch [OPTIONS] [REPO]`

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo watch-status

Check your current watch status.

`fjerb repo watch-status [OPTIONS] [REPO]`

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

`--list`
:   List all watched repos instead of checking status

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo delete

Delete a repository This cannot be undone!

`fjerb repo delete [OPTIONS] <REPO>`

`<REPO>`
:   The repository, as [HOST/]OWNER/NAME

### repo browse

Open a repository's page in your browser.

`fjerb repo browse [OPTIONS] [NAME]`

`[NAME]`
:   The repository, as [HOST/]OWNER/NAME

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo labels

Manage a repo's issue labels.

`fjerb repo labels [OPTIONS] [REPO] <COMMAND>`

Commands: `view`, `create`, `delete`, `edit`.

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

### repo labels view

Show a repo's labels.

`fjerb repo labels view [OPTIONS]`

`-a, --archived`
:   Show archived labels

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo labels create

Create a new label.

`fjerb repo labels create [OPTIONS] <NAME> <COLOR>`

`<NAME>`
:   Name of the new label. You may include a '/' here to namespace the label

`<COLOR>`
:   Color of the new label in hexadecimal format

`-d, --description [<DESCRIPTION>]`
:   A description for the new label. If no argument is given, open the editor

`-e, --exclusive`
:   Make this label exclusive with other labels in the same namespace

`-a, --archived`
:   Create an archived label

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo labels delete

Delete a label.

`fjerb repo labels delete [OPTIONS] <ID>`

`<ID>`
:   The ID or name of the label to delete

### repo labels edit

Edit a label.

`fjerb repo labels edit [OPTIONS] <ID>`

`<ID>`
:   The ID or name of the label to edit

`-n, --name <NAME>`
:   New name for the label

`-c, --color <COLOR>`
:   New color for the label

`-d, --description [<DESCRIPTION>]`
:   New description for the label. If no argument is given, open the editor

`-e, --exclusive <EXCLUSIVE>`
:   New exclusive status [possible values: true, false]

`-a, --archived <ARCHIVED>`
:   New archived status [possible values: true, false]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo edit

Edit a repository's properties.

`fjerb repo edit [OPTIONS] [REPO]`

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

`-a, --archived <ARCHIVED>`
:   Archive or unarchive [possible values: true, false]

`--default-branch <DEFAULT_BRANCH>`
:   Set the default branch

`-d, --description <DESCRIPTION>`
:   Set the description

`--enable-prune <ENABLE_PRUNE>`
:   Remove obsolete remote-tracking references when mirroring [possible values: true, false]

`--mirror-interval <MIRROR_INTERVAL>`
:   Set the interval for push mirrors. Use a string like 8h30m0s

`--name <NAME>`
:   Set the repo's name

`-p, --private <PRIVATE>`
:   Set this repository's private status [possible values: true, false]

`-t, --template <TEMPLATE>`
:   Set if this repository should be a template repository [possible values: true, false]

`-w, --website <WEBSITE>`
:   Set a URL for this repository's website

`-A, --avatar <AVATAR>`
:   Path of the image to set the repository's avatar to

`-u, --unset-avatar`
:   Remove the repo's currently set avatar

### repo units

Manage a repo's units.

`fjerb repo units [OPTIONS] [REPO] <COMMAND>`

Commands: `issues`, `prs`, `actions`, `wiki`, `packages`, `projects`, `releases`.

`[REPO]`
:   The repository, as [HOST/]OWNER/NAME

### repo units issues

Manage the issues unit.

`fjerb repo units issues [OPTIONS]`

`-e, --enable <ENABLE>`
:   Enable or disable issues [possible values: true, false]

### repo units prs

Manage the pull requests unit.

`fjerb repo units prs [OPTIONS]`

`-e, --enable <ENABLE>`
:   Enable or disable pull requests [possible values: true, false]

`--allow-fast-forward-only-merge <ALLOW_FAST_FORWARD_ONLY_MERGE>`
:   Allow fast-forward only merging [possible values: true, false]

`--allow-manual-merge <ALLOW_MANUAL_MERGE>`
:   Allow manual merging [possible values: true, false]

`--allow-merge-commits <ALLOW_MERGE_COMMITS>`
:   Allow merge commits [possible values: true, false]

`--allow-rebase <ALLOW_REBASE>`
:   Allow rebase merging [possible values: true, false]

`--allow-rebase-explicit <ALLOW_REBASE_EXPLICIT>`
:   Allow rebase merging with explicit merge commits [possible values: true, false]

`--allow-rebase-update <ALLOW_REBASE_UPDATE>`
:   Allow updating PR branches by rebase [possible values: true, false]

`--allow-squash-merge <ALLOW_SQUASH_MERGE>`
:   Allow squash merging [possible values: true, false]

`--autodetect-manual-merge <AUTODETECT_MANUAL_MERGE>`
:   Automatically detect manual merges [possible values: true, false]

`--default-allow-maintainer-edit <DEFAULT_ALLOW_MAINTAINER_EDIT>`
:   Allow maintainer edits by default [possible values: true, false]

`--default-delete-branch-after-merge <DEFAULT_DELETE_BRANCH_AFTER_MERGE>`
:   Delete branch after merge by default [possible values: true, false]

`--default-merge-style <DEFAULT_MERGE_STYLE>`
:   Default merge style [possible values: merge, rebase, rebase-merge, squash, fast-forward-only]

`--default-update-style <DEFAULT_UPDATE_STYLE>`
:   Default update style [possible values: rebase, merge]

`--ignore-whitespace-conflicts <IGNORE_WHITESPACE_CONFLICTS>`
:   Ignore whitespace merge conflicts [possible values: true, false]

### repo units actions

Manage the actions unit.

`fjerb repo units actions [OPTIONS]`

`-e, --enable <ENABLE>`
:   Enable or disable actions [possible values: true, false]

### repo units wiki

Manage the wiki unit.

`fjerb repo units wiki [OPTIONS]`

`-e, --enable <ENABLE>`
:   Enable or disable the wiki

    [possible values: true, false]

`--branch <BRANCH>`
:   Set the branch used for the wiki

`--external-url <EXTERNAL_URL>`
:   Set the URL for an external wiki

    If no URL is given, the external wiki is instead disabled.

`--globally-editable <GLOBALLY_EDITABLE>`
:   Set the globally editable state of the wiki

    [possible values: true, false]

### repo units packages

Manage the packages unit.

`fjerb repo units packages [OPTIONS]`

`-e, --enable <ENABLE>`
:   Enable or disable the package registry [possible values: true, false]

### repo units projects

Manage the projects unit.

`fjerb repo units projects [OPTIONS]`

`-e, --enable <ENABLE>`
:   Enable or disable the project board [possible values: true, false]

### repo units releases

Manage the releases unit.

`fjerb repo units releases [OPTIONS]`

`-e, --enable <ENABLE>`
:   Enable or disable releases [possible values: true, false]

### repo collaborators

*Not in fj.* Who may work on the repository.

`fjerb repo collaborators [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `remove`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo collaborators list

*Not in fj.* List them, and what they may do.

`fjerb repo collaborators list [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo collaborators add

*Not in fj.* Give somebody access, or change what they may do.

`fjerb repo collaborators add [OPTIONS] <USERS>...`

`<USERS>...`
:   The users

`-p, --permission <PERMISSION>`
:   What they may do [default: write] [possible values: read, write, admin]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo collaborators remove

*Not in fj.* Take their access away.

`fjerb repo collaborators remove [OPTIONS] <USERS>...`

`<USERS>...`
:   The users

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo teams

*Not in fj.* Which teams of the organisation may work on the repository.

`fjerb repo teams [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `remove`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo teams list

*Not in fj.* List them.

`fjerb repo teams list [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo teams add

*Not in fj.* Give teams access.

`fjerb repo teams add [OPTIONS] <TEAMS>...`

`<TEAMS>...`
:   The names of the teams

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo teams remove

*Not in fj.* Take their access away.

`fjerb repo teams remove [OPTIONS] <TEAMS>...`

`<TEAMS>...`
:   The names of the teams

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo keys

*Not in fj.* Deploy keys: SSH keys for this repository only.

`fjerb repo keys [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `delete`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo keys list

*Not in fj.* List them.

`fjerb repo keys list [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo keys add

*Not in fj.* Add one.

`fjerb repo keys add [OPTIONS] <TITLE> <FILE>`

`<TITLE>`
:   What it is for

`<FILE>`
:   The file with the public key, or - for standard input

`-w, --write`
:   It may push, too

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo keys delete

*Not in fj.* Delete one.

`fjerb repo keys delete [OPTIONS] <ID>`

`<ID>`
:   The number before the key in the list

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo hooks

*Not in fj.* Webhooks: addresses that Forgejo tells what happens.

`fjerb repo hooks [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `edit`, `delete`, `test`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo hooks list

*Not in fj.* List them.

`fjerb repo hooks list [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo hooks add

*Not in fj.* Add one.

`fjerb repo hooks add [OPTIONS] <URL>`

`<URL>`
:   Where it goes

`-e, --event <EVENT>`
:   What it is told, such as push, create, issues, pull_request or release. Can be given several times. Without it, push

`-t, --type <TYPE>`
:   What the other side understands [default: forgejo] [possible values: forgejo, gitea, gogs, slack, discord, dingtalk, telegram, msteams, feishu, wechatwork, packagist]

`-s, --secret <SECRET>`
:   What Forgejo signs the messages with

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--form`
:   Send a form instead of JSON

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo hooks edit

*Not in fj.* Change a webhook. What you leave out stays.

`fjerb repo hooks edit [OPTIONS] <ID>`

`<ID>`
:   The number before the webhook in the list

`-u, --url <URL>`
:   The new address

`-e, --event <EVENT>`
:   What it is told from now on, instead of the events that it has. Can be given several times

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`--on`
:   Switch it on

`--off`
:   Switch it off

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo hooks delete

*Not in fj.* Delete one.

`fjerb repo hooks delete [OPTIONS] <ID>`

`<ID>`
:   The number before the webhook in the list

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo hooks test

*Not in fj.* Send it a test message.

`fjerb repo hooks test [OPTIONS] <ID>`

`<ID>`
:   The number before the webhook in the list

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo topics

*Not in fj.* Topics: words by which the repository is found.

`fjerb repo topics [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `remove`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo topics list

*Not in fj.* List them.

`fjerb repo topics list [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo topics add

*Not in fj.* Add some.

`fjerb repo topics add [OPTIONS] <TOPICS>...`

`<TOPICS>...`
:   The topics

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo topics remove

*Not in fj.* Take some away.

`fjerb repo topics remove [OPTIONS] <TOPICS>...`

`<TOPICS>...`
:   The topics

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo mirrors

*Not in fj.* Copies of the repository on other servers.

`fjerb repo mirrors [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `delete`, `sync`, `pull`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo mirrors list

*Not in fj.* List the repositories that this one is pushed to.

`fjerb repo mirrors list [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo mirrors add

*Not in fj.* Push this repository to another one from now on.

`fjerb repo mirrors add [OPTIONS] <URL>`

`<URL>`
:   The address of the other repository

`-i, --interval <INTERVAL>`
:   How often, for example 8h0m0s [default: 8h0m0s]

`-c, --on-commit`
:   Also whenever something is pushed here

`-b, --branch <BRANCH>`
:   Only branches that fit this pattern

`-u, --user <USER>`
:   The user name there

`--password-file <PASSWORD_FILE>`
:   The file with the password or token there, or - for standard input

`-S, --ssh`
:   Use SSH, with a key that is shown then

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo mirrors delete

*Not in fj.* Stop pushing to one.

`fjerb repo mirrors delete [OPTIONS] <NAME>`

`<NAME>`
:   Its name in the list

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo mirrors sync

*Not in fj.* Push to all of them now.

`fjerb repo mirrors sync [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo mirrors pull

*Not in fj.* Get what is new, when this repository is a copy of another one itself.

`fjerb repo mirrors pull [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### repo sync

*Not in fj.* Bring what is new in the original into a fork.

`fjerb repo sync [OPTIONS]`

`-b, --branch <BRANCH>`
:   The branch. Without it, the main one

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo transfer

*Not in fj.* Give the repository to somebody else.

`fjerb repo transfer [OPTIONS] <NEW_OWNER>`

`<NEW_OWNER>`
:   The user or organisation that gets it

`-y, --yes`
:   Don't ask first

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo accept-transfer

*Not in fj.* Take a repository that somebody wants to give you.

`fjerb repo accept-transfer [OPTIONS]`

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo reject-transfer

*Not in fj.* Refuse a repository that somebody wants to give you.

`fjerb repo reject-transfer [OPTIONS]`

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### repo generate

*Not in fj.* Make a new repository from a template.

`fjerb repo generate [OPTIONS] <TEMPLATE> <NEW>`

`<TEMPLATE>`
:   The template, as [HOST/]OWNER/NAME

`<NEW>`
:   The new repository, as [OWNER/]NAME

`-P, --private`
:   Only those who are given access can see it

`-d, --description <DESCRIPTION>`
:   What the repository is about, in a line

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo checks

*Not in fj.* Show the checks of a commit.

`fjerb repo checks [OPTIONS] [REF]`

`[REF]`
:   The branch, tag or commit. Without it, the main branch

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo set-check

*Not in fj.* Report a check of your own for a commit.

`fjerb repo set-check [OPTIONS] <REF> <CONTEXT> <STATE>`

`<REF>`
:   The branch, tag or commit

`<CONTEXT>`
:   The name of the check

`<STATE>`
:   How it went [possible values: pending, success, warning, failure, error]

`-d, --description <DESCRIPTION>`
:   A few words about it

`-u, --url <URL>`
:   Where to read more

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo commits

*Not in fj.* List commits, the newest first.

`fjerb repo commits [OPTIONS]`

`-b, --branch <BRANCH>`
:   The branch, tag or commit to begin at

`--path <PATH>`
:   Only those that changed this file or folder

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo files

*Not in fj.* Print a file, or list a folder.

`fjerb repo files [OPTIONS] [PATH]`

`[PATH]`
:   The file or folder. Without it, the topmost folder

`-b, --ref <REF>`
:   The branch, tag or commit. Without it, the main branch

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo write-file

*Not in fj.* Add or change a file, without a clone.

`fjerb repo write-file [OPTIONS] <PATH>`

`<PATH>`
:   The path of the file in the repository

`-f, --from <FROM>`
:   A file with the content, or - for standard input. Without it, your editor opens

`-b, --branch <BRANCH>`
:   The branch. Without it, the main one

`-B, --new-branch <NEW_BRANCH>`
:   Put the commit on a new branch with this name

`-m, --message <MESSAGE>`
:   The message of the commit

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo delete-file

*Not in fj.* Delete a file, without a clone.

`fjerb repo delete-file [OPTIONS] <PATH>`

`<PATH>`
:   The path of the file in the repository

`-b, --branch <BRANCH>`
:   The branch. Without it, the main one

`-B, --new-branch <NEW_BRANCH>`
:   Put the commit on a new branch with this name

`-m, --message <MESSAGE>`
:   The message of the commit

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo times

*Not in fj.* List the time spent on all issues and pull requests.

`fjerb repo times [OPTIONS]`

`-u, --user <USER>`
:   Only that of this user

`--since <SINCE>`
:   From this day on, such as 2026-12-31

`--before <BEFORE>`
:   Before this day

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo stargazers

*Not in fj.* List who starred the repository.

`fjerb repo stargazers [OPTIONS]`

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### repo forks

*Not in fj.* List the forks of the repository.

`fjerb repo forks [OPTIONS]`

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## issue

Issues.

`fjerb issue [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue create

Create a new issue on a repo.

`fjerb issue create [OPTIONS] <TITLE>`

`<TITLE>`
:   Title of the issue

`--body <BODY>`
:   The text body of the issue

    Leaving this out will open your editor, unless --body-file is specified.

`--body-file <BODY_FILE>`
:   The file to read the text body of the issue from

`--template <TEMPLATE>`
:   The template to use when creating an issue

    If the repo has disabled blank issues, this flag is required.

`--no-template`
:   Don't use a template for this issue

    If the repo has disabled blank issues, this will fail.

`--milestone <MILESTONE>`
:   Add this issue to the given milestone

`-r, --repo <REPO>`
:   The repo to create this issue on

`--web`
:   Open the issue creation page in your web browser

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue edit

Edit an issue.

`fjerb issue edit [OPTIONS] <ISSUE> <COMMAND>`

Commands: `title`, `body`, `comment`, `labels`, `milestone`.

`<ISSUE>`
:   The issue to edit

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue edit title

Edit an issue's title.

`fjerb issue edit <ISSUE> title [OPTIONS] [NEW_TITLE]`

`[NEW_TITLE]`
:   The new title. Without it, your editor opens

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue edit body

Edit an issue's text content.

`fjerb issue edit <ISSUE> body [OPTIONS] [NEW_BODY]`

`[NEW_BODY]`
:   The new text. Without it, your editor opens

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue edit comment

Edit a comment on an issue.

`fjerb issue edit <ISSUE> comment [OPTIONS] <IDX> [NEW_BODY]`

`<IDX>`
:   Which comment, counted from 0

`[NEW_BODY]`
:   The new text. Without it, your editor opens

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue edit labels

Edit an issue's labels.

`fjerb issue edit <ISSUE> labels [OPTIONS]`

`-a, --add <ADD>`
:   The labels to add

`-r, --rm <RM>`
:   The labels to remove

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue edit milestone

Edit an issue's milestone.

`fjerb issue edit <ISSUE> milestone [OPTIONS] <NEW_MILESTONE|--unset>`

`[NEW_MILESTONE]`
:   The milestone, by its title or number

`-u, --unset`
:   Take it out of its milestone

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue comment

Add a comment on an issue.

`fjerb issue comment [OPTIONS] <ISSUE> [BODY]`

`<ISSUE>`
:   The issue to comment on

`[BODY]`
:   The text content of the comment

    Leaving this out will open your editor, unless --body-file is specified.

`--body-file <BODY_FILE>`
:   The file to read the text content of the comment from

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue assign

Assign users to an issue.

`fjerb issue assign [OPTIONS] <ISSUE> [USERS]...`

`<ISSUE>`
:   The issue to assign users to

`[USERS]...`
:   The usernames of the users to assign to this issue

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue unassign

Unassign users from an issue.

`fjerb issue unassign [OPTIONS] <ISSUE> [USERS]...`

`<ISSUE>`
:   The issue to unassign users from

`[USERS]...`
:   The usernames of the users to unassign from this issue

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue reopen

*Not in fj.* Open a closed issue again.

`fjerb issue reopen [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue to open again

`-w, --with-msg [<WITH_MSG>]`
:   A comment to leave before opening it again

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue close

Close an issue.

`fjerb issue close [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue to close

`-w, --with-msg [<WITH_MSG>]`
:   A comment to leave on the issue before closing it

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue delete

*Not in fj.* Delete an issue, a pull request or a comment, for good.

`fjerb issue delete [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`-c, --comment <COMMENT>`
:   A comment instead: its place in `issue view ISSUE comments`, from 0

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue pin

*Not in fj.* Pin an issue to the top of the repository's list.

`fjerb issue pin [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`-p, --position <POSITION>`
:   At which place, from 1. One that is pinned already moves there

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue pinned

*Not in fj.* Show the pinned issues, in their order.

`fjerb issue pinned [OPTIONS]`

Also `-r, --repo <REPO>` and `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue unpin

*Not in fj.* Take a pinned issue down.

`fjerb issue unpin [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue lock

*Not in fj.* Let only those who may write to the repository comment (Forgejo 17 or later).

`fjerb issue lock [OPTIONS] <ISSUE> <REASON>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`<REASON>`
:   Why, for everybody to read: Spam, Off-topic, Too heated, Resolved, or your own words

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue unlock

*Not in fj.* Let everybody comment again (Forgejo 17 or later).

`fjerb issue unlock [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue attach

*Not in fj.* Attach files to an issue or comment.

`fjerb issue attach [OPTIONS] <ISSUE> <FILES>...`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`<FILES>...`
:   The files

`-c, --comment <COMMENT>`
:   A comment instead: its place in `issue view ISSUE comments`, from 0

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue attachments

*Not in fj.* Look after the files that are attached to an issue or comment.

`fjerb issue attachments [OPTIONS] <COMMAND>`

Commands: `list`, `rename`, `delete`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue attachments list

*Not in fj.* Show the attached files.

`fjerb issue attachments list [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`-c, --comment <COMMENT>`
:   A comment instead: its place in `issue view ISSUE comments`, from 0

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue attachments rename

*Not in fj.* Give an attached file another name.

`fjerb issue attachments rename [OPTIONS] <ISSUE> <NAME> <NEW_NAME>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`<NAME>`
:   The name of the file, or its id when several have the same name

`<NEW_NAME>`
:   Its new name

`-c, --comment <COMMENT>`
:   A comment instead: its place in `issue view ISSUE comments`, from 0

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue attachments delete

*Not in fj.* Delete an attached file, for good.

`fjerb issue attachments delete [OPTIONS] <ISSUE> <NAME>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`<NAME>`
:   The name of the file, or its id when several have the same name

`-c, --comment <COMMENT>`
:   A comment instead: its place in `issue view ISSUE comments`, from 0

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue react

*Not in fj.* Add a reaction, and show who reacted how.

`fjerb issue react [OPTIONS] <ISSUE> [REACTION]`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`[REACTION]`
:   +1, -1, laugh, hooray, confused, heart, rocket or eyes, or the emoji itself. Without it, only show them. Put `--` before -1

`-c, --comment <COMMENT>`
:   A comment instead: its place in `issue view ISSUE comments`, from 0

`--rm`
:   Take yours back

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue due

*Not in fj.* Show or set the day when it should be done.

`fjerb issue due [OPTIONS] <ISSUE> [DATE]`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`[DATE]`
:   The day, as YYYY-MM-DD. Without it, show the one that is set

`-u, --unset`
:   Take it out of its milestone

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue label

*Not in fj.* Change the labels of several issues at once.

`fjerb issue label [OPTIONS] <ISSUES>...`

`<ISSUES>...`
:   The issues and pull requests, each as [[HOST/]OWNER/NAME]#NUMBER

`-a, --add <ADD>`
:   The labels to add

`-r, --rm <RM>`
:   The labels to remove

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue subscribe

*Not in fj.* Get notifications about an issue.

`fjerb issue subscribe [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`-u, --user <USER>`
:   Somebody else instead of you, which only an administrator of the server may

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue subscribers

*Not in fj.* Show who subscribed to an issue. Whoever took part in it, or watches the repository, gets notifications too.

`fjerb issue subscribers [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue unsubscribe

*Not in fj.* Get no more notifications about an issue.

`fjerb issue unsubscribe [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`-u, --user <USER>`
:   Somebody else instead of you, which only an administrator of the server may

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue timeline

*Not in fj.* Show everything that happened to an issue.

`fjerb issue timeline [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue time

*Not in fj.* Keep track of the time that issues take.

`fjerb issue time [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `delete`, `start`, `stop`, `cancel`, `running`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue time list

*Not in fj.* Show the time spent on an issue.

`fjerb issue time list [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue time add

*Not in fj.* Add time spent on an issue.

`fjerb issue time add [OPTIONS] <ISSUE> <DURATION>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`<DURATION>`
:   How long, for example 1h30m, 45m or 2d

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue time delete

*Not in fj.* Delete an entry.

`fjerb issue time delete [OPTIONS] <ISSUE> <ID>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

`<ID>`
:   The number before the entry in `issue time list`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue time start

*Not in fj.* Start the stopwatch.

`fjerb issue time start [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue time stop

*Not in fj.* Stop the stopwatch, and add the time to the issue.

`fjerb issue time stop [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue time cancel

*Not in fj.* Stop the stopwatch, and forget the time.

`fjerb issue time cancel [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue time running

*Not in fj.* Show the stopwatches that are running.

`fjerb issue time running [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue search

Search for an issue in a repo.

`fjerb issue search [OPTIONS] [QUERY]`

`[QUERY]`
:   Words to search for

`-r, --repo <REPO>`
:   The repo to search in

`-l, --labels <LABELS>`
:   Only those with these labels, separated by commas

`-c, --creator <CREATOR>`
:   Only those that this user has made

`-a, --assignee <ASSIGNEE>`
:   Only those that this user is assigned to

`-s, --state <STATE>`
:   Filter issues by state. Default: open [possible values: open, closed, all]

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

`--all`
:   Display all issues

`-m, --milestones <MILESTONES>`
:   Comma-separated list of milestones to filter by

`-e, --everywhere`
:   In all repositories that you can see

    Not in fj.

`-u, --unassigned`
:   Only those that nobody is assigned to

    Not in fj.

`-b, --unblocked`
:   Only those that no open issue blocks (see `issue depend`)

    Not in fj.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue view

View an issue's info.

`fjerb issue view [OPTIONS] <ID> [COMMAND]`

Commands: `body`, `comment`, `comments`, `assignees`.

`<ID>`
:   The issue to view

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue view body

View an issue's title and body. The default.

`fjerb issue view <ID> body [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue view comment

View a specific comment.

`fjerb issue view <ID> comment [OPTIONS] <IDX>`

`<IDX>`
:   Which comment, counted from 0

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue view comments

List every comment.

`fjerb issue view <ID> comments [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue view assignees

List the users assigned to this issue.

`fjerb issue view <ID> assignees [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue templates

List the issue templates in a repo.

`fjerb issue templates [OPTIONS]`

`-r, --repo <REPO>`
:   The repo to view the templates of

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue browse

Open an issue in your browser.

`fjerb issue browse [OPTIONS] <ID>`

`<ID>`
:   The issue

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue depend

Manage issues this issue depends on.

`fjerb issue depend [OPTIONS] <COMMAND>`

Commands: `add`, `remove`, `list`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue depend add

Add one or more dependencies.

`fjerb issue depend add [OPTIONS] <ISSUE> [TARGET]...`

`<ISSUE>`
:   The issue to operate on

`[TARGET]...`
:   One or more issues to add as dependencies

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue depend remove

Remove one or more dependencies.

`fjerb issue depend remove [OPTIONS] <ISSUE> [TARGET]...`

`<ISSUE>`
:   The issue to operate on

`[TARGET]...`
:   One or more issues to remove from dependencies

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue depend list

List dependencies.

`fjerb issue depend list [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue whose dependencies to list

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### issue block

Manage issues this issue blocks.

`fjerb issue block [OPTIONS] <COMMAND>`

Commands: `add`, `remove`, `list`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue block add

Add one or more blocking relationships.

`fjerb issue block add [OPTIONS] <ISSUE> [TARGET]...`

`<ISSUE>`
:   The issue to operate on

`[TARGET]...`
:   One or more issues this issue should block

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue block remove

Remove one or more blocking relationships.

`fjerb issue block remove [OPTIONS] <ISSUE> [TARGET]...`

`<ISSUE>`
:   The issue to operate on

`[TARGET]...`
:   One or more issues to unblock

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### issue block list

List blockers.

`fjerb issue block list [OPTIONS] <ISSUE>`

`<ISSUE>`
:   The issue whose blockers to list

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## pr

Pull requests.

`fjerb pr [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### pr search

Search a repository's pull requests.

`fjerb pr search [OPTIONS] [QUERY]`

`[QUERY]`
:   Words to search for

`-l, --labels <LABELS>`
:   Only those with these labels, separated by commas

`-c, --creator <CREATOR>`
:   Only those that this user has made

`-a, --assignee <ASSIGNEE>`
:   Only those that this user is assigned to

`-s, --state <STATE>`
:   Filter PRs by state. Default: open [possible values: open, closed, all]

`-r, --repo <REPO>`
:   The repo to search in

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

`--all`
:   Display all pull requests

`-m, --milestones <MILESTONES>`
:   Comma-separated list of milestones to filter by

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr create

Create a new pull request.

`fjerb pr create [OPTIONS] [TITLE]`

`[TITLE]`
:   What to name the new pull request

    Prefix with "WIP: " to mark this PR as a draft.

`--base <BASE>`
:   The branch to merge onto

`--head <HEAD>`
:   The branch to pull changes from

`--body <BODY>`
:   The text body of the pull request

    Leaving this out will open your editor, unless --body-file is specified.

`--body-file <BODY_FILE>`
:   The file to read the text from; `-` is standard input

`-A, --autofill`
:   Automatically populate the PR's title and body from its commits

    If there's a single commit, the PR will match its title and contents. Otherwise the title will be the branch title, and the contents will include a list of every commit's message.

`-r, --repo <REPO>`
:   The repo to create this pull request on

`-w, --web`
:   Open the PR creation page in your web browser

`-a, --agit`
:   Open the PR using AGit workflow

`--milestone <MILESTONE>`
:   Add this PR to the given milestone

`-p, --push`
:   Push the branch first. One that was never pushed always is

    Not in fj.

`-u, --update`
:   When there is an open pull request from this branch already, change its title and body to what is given here, instead of making another

    Not in fj.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr overview

*Not in fj.* Show the open pull requests, with their checks and reviews, and whether they can be merged.

`fjerb pr overview [OPTIONS]`

`-r, --repo <REPO>`
:   The repo to search in

`-c, --creator <CREATOR>`
:   Only those that this user has made

`-b, --base <BASE>`
:   Only those into this branch

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view

View the contents of a pull request.

`fjerb pr view [OPTIONS] [ID] [COMMAND]`

Commands: `body`, `comment`, `comments`, `labels`, `assignees`, `diff`, `files`, `commits`.

`[ID]`
:   The pull request to view

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view body

View the title and body of a pull request.

`fjerb pr view body [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view comment

View a comment on a pull request.

`fjerb pr view comment [OPTIONS] <IDX>`

`<IDX>`
:   The index of the comment to view, 0-indexed

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view comments

View all comments on a pull request.

`fjerb pr view comments [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view labels

View the labels applied to a pull request.

`fjerb pr view labels [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view assignees

List the users assigned to this pull request.

`fjerb pr view assignees [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view diff

View the diff between the base and head branches of a pull request.

`fjerb pr view diff [OPTIONS]`

`-p, --patch`
:   Get the diff in patch format

`-e, --editor`
:   View the diff in your text editor

### pr view files

View the files changed in a pull request.

`fjerb pr view files [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr view commits

View the commits in a pull request.

`fjerb pr view commits [OPTIONS]`

`-o, --oneline`
:   View one commit per line

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr status

View the mergability and CI status of a pull request.

`fjerb pr status [OPTIONS] [ID]`

`[ID]`
:   The pull request to view

`--wait`
:   Wait for all checks to finish before exiting

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr checkout

Checkout a pull request in a new branch.

`fjerb pr checkout [OPTIONS] <ID>`

`<ID>`
:   The pull request to check out

    Prefix with ^ to get a pull request from the parent repo.

`--branch-name <NAME>`
:   The name to give the newly created branch

    Defaults to naming after the host url, repo owner, and PR number.

`-S, --ssh [<SSH>]`
:   Pull the commits using SSH instead of HTTP(S)

    [possible values: true, false]

`-I, --identity-file <IDENTITY_FILE>`
:   An SSH key file to use when cloning over SSH

`-t, --track`
:   Give the branch the name it has in the pull request, and let git pull and git push go there

    Not in fj.

### pr comment

Add a comment on a pull request.

`fjerb pr comment [OPTIONS] [PR] [BODY]`

`[PR]`
:   The pull request to comment on

`[BODY]`
:   The text content of the comment

    Leaving this out will open your editor, unless --body-file is specified.

`--body-file <BODY_FILE>`
:   The file to read the text content of the comment from

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr assign

Assign users to a pull request.

`fjerb pr assign [OPTIONS] [USERS]...`

`[USERS]...`
:   The usernames of the users to assign to this PR

`-p, --pr <PR>`
:   The pull request, instead of the one of the branch that is checked out

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr unassign

Unassign users from a pull request.

`fjerb pr unassign [OPTIONS] [USERS]...`

`[USERS]...`
:   The usernames of the users to unassign from this PR

`-p, --pr <PR>`
:   The pull request, instead of the one of the branch that is checked out

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr depend

Manage issues this pull request depends on.

`fjerb pr depend [OPTIONS] <COMMAND>`

Commands: `add`, `remove`, `list`.

### pr depend add

Add one or more dependencies.

`fjerb pr depend add [OPTIONS] [TARGET]...`

`[TARGET]...`
:   One or more issues to add as dependencies

`-p, --pr <PR>`
:   The pull request to operate on

### pr depend remove

Remove one or more dependencies.

`fjerb pr depend remove [OPTIONS] [TARGET]...`

`[TARGET]...`
:   One or more issues to remove from dependencies

`-p, --pr <PR>`
:   The pull request to operate on

### pr depend list

List dependencies.

`fjerb pr depend list [OPTIONS]`

`-p, --pr <PR>`
:   The pull request whose dependencies to list

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr block

Manage issues this pull request blocks.

`fjerb pr block [OPTIONS] <COMMAND>`

Commands: `add`, `remove`, `list`.

### pr block add

Add one or more blocking relationships.

`fjerb pr block add [OPTIONS] [TARGET]...`

`[TARGET]...`
:   One or more issues this pull request should block

`-p, --pr <PR>`
:   The pull request to operate on

### pr block remove

Remove one or more blocking relationships.

`fjerb pr block remove [OPTIONS] [TARGET]...`

`[TARGET]...`
:   One or more issues to unblock

`-p, --pr <PR>`
:   The pull request to operate on

### pr block list

List blockers.

`fjerb pr block list [OPTIONS]`

`-p, --pr <PR>`
:   The pull request whose blockers to list

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr edit

Edit the contents of a pull request.

`fjerb pr edit [OPTIONS] [PR] <COMMAND>`

Commands: `title`, `body`, `comment`, `labels`, `milestone`.

`[PR]`
:   The pull request to edit

### pr edit title

Edit the title.

`fjerb pr edit title [OPTIONS] [NEW_TITLE]`

`[NEW_TITLE]`
:   New PR title

    Leaving this out will open the current title in your editor.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr edit body

Edit the text body.

`fjerb pr edit body [OPTIONS] [NEW_BODY]`

`[NEW_BODY]`
:   New PR body

    Leaving this out will open the current body in your editor.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr edit comment

Edit a comment.

`fjerb pr edit comment [OPTIONS] <IDX> [NEW_BODY]`

`<IDX>`
:   The index of the comment to edit, 0-indexed

`[NEW_BODY]`
:   New comment body

    Leaving this out will open the current body in your editor.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr edit labels

Edit the applied labels.

`fjerb pr edit labels [OPTIONS]`

`-a, --add <ADD>`
:   The labels to add

`-r, --rm <RM>`
:   The labels to remove

### pr edit milestone

Edit a PR's milestone.

`fjerb pr edit milestone [OPTIONS] <NEW_MILESTONE|--unset>`

`[NEW_MILESTONE]`
:   The milestone, by its title or number

`-u, --unset`
:   Take it out of its milestone

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr update

*Not in fj.* Bring what is new in the base into the branch of a pull request, on the server.

`fjerb pr update [OPTIONS] [PR]`

`[PR]`
:   The pull request, instead of the one of the branch that is checked out

`-r, --rebase`
:   Rebase the branch, instead of merging the base into it

### pr reopen

*Not in fj.* Open a closed pull request again.

`fjerb pr reopen [OPTIONS] [PR]`

`[PR]`
:   The pull request, instead of the one of the branch that is checked out

`-w, --with-msg [<WITH_MSG>]`
:   A comment to leave before opening it again

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr close

Close a pull request, without merging.

`fjerb pr close [OPTIONS] [PR]`

`[PR]`
:   The pull request to close

`-w, --with-msg [<WITH_MSG>]`
:   A comment to add before closing

    Adding without an argument will open your editor

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr merge

Merge a pull request.

`fjerb pr merge [OPTIONS] [PR]`

`[PR]`
:   The pull request to merge

`-M, --method <METHOD>`
:   The merge style to use [possible values: merge, rebase, rebase-merge, squash, manual, fast-forward-only]

`-d, --delete`
:   Option to delete the corresponding branch afterwards

`-t, --title <TITLE>`
:   The title of the merge or squash commit to be created

`-m, --message [<MESSAGE>]`
:   The body of the merge or squash commit to be created

`-a, --auto`
:   Merge when the checks have passed that the base branch requires. If it requires none, the first one that passes is enough

    Not in fj.

`--cancel-auto`
:   Take back an earlier --auto

    Not in fj.

`--head-commit <HEAD_COMMIT>`
:   Merge only if this is still the last commit of the pull request, given in full

    Not in fj.

### pr browse

Open a pull request in your browser.

`fjerb pr browse [OPTIONS] [ID]`

`[ID]`
:   The pull request to open in your browser

### pr review

Manage reviews on a pull request.

`fjerb pr review [OPTIONS] [ID] [COMMAND]`

Commands: `list`, `request`, `unrequest`, `approve`, `request-changes`, `comment`, `draft`, `dismiss`, `undismiss`, `delete`.

`[ID]`
:   The pull request to act on

### pr review list

List reviews on a pull request.

`fjerb pr review list [OPTIONS]`

`-c, --comments`
:   List inline comments in reviews on a pull request

`-a, --all`
:   Include all reviews, including stale and dismissed ones

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr review request

Request reviewer on a pull request.

`fjerb pr review request [OPTIONS] <REVIEWERS|--team <TEAM_REVIEWERS>>`

`[REVIEWERS]...`
:   The usernames of the users to request a review from

`-t, --team <TEAM_REVIEWERS>`
:   The team names to request a review from

### pr review unrequest

*Not in fj.* Take back a request for a review.

`fjerb pr review unrequest [OPTIONS] <REVIEWERS|--team <TEAM_REVIEWERS>>`

`[REVIEWERS]...`
:   The usernames of the users not to ask any longer

`-t, --team <TEAM_REVIEWERS>`
:   The names of the teams not to ask any longer

### pr review approve

*Not in fj.* Approve a pull request.

`fjerb pr review approve [OPTIONS]`

`-b, --body [<BODY>]`
:   What to say about the whole of it

    Using this flag without an argument will open your editor.

`--body-file <BODY_FILE>`
:   Read that from a file, or from standard input with -

`-l, --line <LINE>`
:   Comment on a line: PATH:LINE:TEXT. Can be given several times

    LINE is a number, such as 12, or a range, such as 12-15. ^12 is line 12 as it was before the change, for lines that were removed. The diff has to show the line.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr review request-changes

*Not in fj.* Say what has to change before a pull request can be merged.

`fjerb pr review request-changes [OPTIONS]`

`-b, --body [<BODY>]`
:   What has to change

    Leaving this out will open your editor, unless --body-file is specified.

`--body-file <BODY_FILE>`
:   Read that from a file, or from standard input with -

`-l, --line <LINE>`
:   Comment on a line: PATH:LINE:TEXT. Can be given several times

    LINE is a number, such as 12, or a range, such as 12-15. ^12 is line 12 as it was before the change, for lines that were removed. The diff has to show the line.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr review comment

*Not in fj.* Review a pull request without approving it or asking for changes.

`fjerb pr review comment [OPTIONS]`

`-b, --body [<BODY>]`
:   What to say about the whole of it

    Leaving this out will open your editor, unless there is a --body-file or a --line.

`--body-file <BODY_FILE>`
:   Read that from a file, or from standard input with -

`-l, --line <LINE>`
:   Comment on a line: PATH:LINE:TEXT. Can be given several times

    LINE is a number, such as 12, or a range, such as 12-15. ^12 is line 12 as it was before the change, for lines that were removed. The diff has to show the line.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr review draft

*Not in fj.* Collect comments, and send them later: `approve`, `request-changes` or `comment` send all of them. Without options, show them.

`fjerb pr review draft [OPTIONS]`

`-b, --body [<BODY>]`
:   What to say about the whole of it

    Using this flag without an argument will open your editor.

`--body-file <BODY_FILE>`
:   Read that from a file, or from standard input with -

`-l, --line <LINE>`
:   Comment on a line: PATH:LINE:TEXT. Can be given several times

    LINE is a number, such as 12, or a range, such as 12-15. ^12 is line 12 as it was before the change, for lines that were removed. The diff has to show the line.

`--rm <RM>`
:   Take out the comment with this id

`--discard`
:   Throw all of it away

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr review dismiss

*Not in fj.* Dismiss a review, so that it doesn't count any longer.

`fjerb pr review dismiss [OPTIONS] <REVIEW>`

`<REVIEW>`
:   Whose review: the newest one of this user that counts, or the id of one

`-m, --message <MESSAGE>`
:   Why

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr review undismiss

*Not in fj.* Let a dismissed review count again.

`fjerb pr review undismiss [OPTIONS] <REVIEW>`

`<REVIEW>`
:   Whose review: the newest dismissed one of this user, or the id of one

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### pr review delete

*Not in fj.* Delete a review, with its comments.

`fjerb pr review delete [OPTIONS] <REVIEW>`

`<REVIEW>`
:   Whose review: a user who has only one here, or the id of one

## milestone

Milestones.

`fjerb milestone [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### milestone search

Search for milestones.

`fjerb milestone search [OPTIONS]`

`--state <STATE>`
:   Filter milestones by state [default: open] [possible values: open, closed, all]

`--title <TITLE>`
:   Filter milestones by title

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### milestone create

Create a new milestone.

`fjerb milestone create [OPTIONS] --state <STATE> <TITLE>`

`<TITLE>`
:   Title of the milestone to create

`--description [<DESCRIPTION>]`
:   Description of the milestone to create. Omit to invoke editor

`--state <STATE>`
:   State of the milestone to create [possible values: open, closed]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### milestone view

View a milestone.

`fjerb milestone view [OPTIONS] <TITLE>`

`<TITLE>`
:   Title or ID of the milestone to view

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### milestone edit

Edit a milestone.

`fjerb milestone edit [OPTIONS] <TITLE>`

`<TITLE>`
:   Title of the milestone to edit

`--description <DESCRIPTION>`
:   New description for the milestone

`--state <STATE>`
:   New state for the milestone [possible values: open, closed]

`--new-title <NEW_TITLE>`
:   New title for the milestone

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### milestone delete

Delete a milestone.

`fjerb milestone delete [OPTIONS] <TITLE>`

`<TITLE>`
:   Title or ID of the milestone to delete

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

## wiki

The wiki of a repository.

`fjerb wiki [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### wiki contents

List the pages.

`fjerb wiki contents [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### wiki view

Show a page.

`fjerb wiki view [OPTIONS] <PAGE>`

`<PAGE>`
:   The name of the page

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### wiki clone

Clone the wiki, which is a git repository of its own.

`fjerb wiki clone [OPTIONS]`

`-p, --path <PATH>`
:   The directory for it, instead of one with the repository's name and `-wiki`

`-S, --ssh [<SSH>]`
:   Clone the repo over SSH instead of HTTP(S) [possible values: true, false]

`-I, --identity-file <IDENTITY_FILE>`
:   An SSH key file to use when cloning over SSH

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### wiki browse

Open a page in your browser.

`fjerb wiki browse [OPTIONS] <PAGE>`

`<PAGE>`
:   The name of the page

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### wiki create

*Not in fj.* Create a page.

`fjerb wiki create [OPTIONS] <TITLE>`

`<TITLE>`
:   Its title

`-b, --body <BODY>`
:   What it says, as Markdown. Without it, your editor opens

`--body-file <BODY_FILE>`
:   A file with it, or - for standard input

`-m, --message <MESSAGE>`
:   The message of the commit

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### wiki edit

*Not in fj.* Change a page, or its title.

`fjerb wiki edit [OPTIONS] <PAGE>`

`<PAGE>`
:   The name of the page

`-t, --title <TITLE>`
:   Its new title. By itself, only that changes

`-b, --body <BODY>`
:   What it says, as Markdown. Without it, your editor opens

`--body-file <BODY_FILE>`
:   A file with it, or - for standard input

`-m, --message <MESSAGE>`
:   The message of the commit

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### wiki delete

*Not in fj.* Delete a page.

`fjerb wiki delete [OPTIONS] <PAGE>`

`<PAGE>`
:   The name of the page

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### wiki revisions

*Not in fj.* List the changes of a page.

`fjerb wiki revisions [OPTIONS] <PAGE>`

`<PAGE>`
:   The name of the page

`-p, --page <NUMBER>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## actions

Forgejo Actions: tasks, variables, secrets, and starting a workflow.

`fjerb actions [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions tasks

List the tasks on a repo.

`fjerb actions tasks [OPTIONS]`

`-p, --page <PAGE>`
:   The page to show. One page always includes up to 20 tasks [default: 1]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions runs

*Not in fj.* What Actions did: look at runs, read their logs, run them again.

`fjerb actions runs [OPTIONS] <COMMAND>`

Commands: `list`, `view`, `logs`, `rerun`, `cancel`, `delete`, `browse`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions runs list

*Not in fj.* List the runs, the newest first.

`fjerb actions runs list [OPTIONS]`

`-s, --status <STATUS>`
:   Only those that are like this [possible values: success, failure, cancelled, skipped, waiting, running, blocked]

`-b, --branch <BRANCH>`
:   Only those of this branch

`-w, --workflow <WORKFLOW>`
:   Only those of this workflow, named by its file, such as ci.yml

`-e, --event <EVENT>`
:   Only those that this event started, such as push or pull_request

`-c, --commit <COMMIT>`
:   Only those of this commit, given in full

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions runs view

*Not in fj.* Show a run and its jobs, with the steps of those that failed.

`fjerb actions runs view [OPTIONS] [RUN]`

`[RUN]`
:   The number of the run. Left out: the newest of the branch that is checked out or, with --repo, of the repository

`-s, --steps`
:   The steps of every job

`-w, --wait`
:   Wait until the run is finished. The exit status is 1 if it didn't succeed

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions runs logs

*Not in fj.* Print the logs of a run's jobs.

`fjerb actions runs logs [OPTIONS] [RUN]`

`[RUN]`
:   The number of the run. Left out: the newest of the branch that is checked out or, with --repo, of the repository

`-j, --job <JOB>`
:   Only this job, by its name or id

`--failed`
:   Only the jobs that failed

`-f, --follow`
:   Go on until the jobs are finished. The exit status is 1 if they didn't succeed

`-t, --time`
:   Leave the time at the start of each line

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions runs rerun

*Not in fj.* Run it again. The Forgejo has to be version 17 or later.

`fjerb actions runs rerun [OPTIONS] [RUN]`

`[RUN]`
:   The number of the run. Left out: the newest of the branch that is checked out or, with --repo, of the repository

`-j, --job <JOB>`
:   Only this job and those that need it, by its name or id

`--failed`
:   Only the jobs that failed or were cancelled, and those that need them

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions runs cancel

*Not in fj.* Stop a run that isn't finished.

`fjerb actions runs cancel [OPTIONS] <RUN>`

`<RUN>`
:   The number of the run

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions runs delete

*Not in fj.* Delete a run that is finished, with its logs.

`fjerb actions runs delete [OPTIONS] <RUN>`

`<RUN>`
:   The number of the run

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions runs browse

*Not in fj.* Open a run in your browser.

`fjerb actions runs browse [OPTIONS] [RUN]`

`[RUN]`
:   The number of the run. Left out: the newest of the branch that is checked out or, with --repo, of the repository

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions runners

*Not in fj.* Runners: the programs that do the jobs of Actions.

`fjerb actions runners [OPTIONS] <COMMAND>`

Commands: `list`, `jobs`, `add`, `delete`.

`-o, --org <ORG>`
:   Those of this organisation instead

`--mine`
:   Your own, for all of your repositories

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions runners list

*Not in fj.* List them.

`fjerb actions runners list [OPTIONS]`

`-a, --all`
:   Also those of the organisation and of the whole forge that work for it

`-o, --org <ORG>`
:   Those of this organisation instead

`--mine`
:   Your own, for all of your repositories

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions runners jobs

*Not in fj.* List the jobs that wait for a runner, with the reason, and those that run.

`fjerb actions runners jobs [OPTIONS]`

`-l, --labels <LABELS>`
:   Only jobs that a runner with these labels could do, such as docker,arm64

`-o, --org <ORG>`
:   Those of this organisation instead

`--mine`
:   Your own, for all of your repositories

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions runners add

*Not in fj.* Make a new one, and print what it needs to sign in.

`fjerb actions runners add [OPTIONS] <NAME>`

`<NAME>`
:   Its name

`-d, --description <DESCRIPTION>`
:   What it is for

`-o, --org <ORG>`
:   Those of this organisation instead

`--ephemeral`
:   It does one job only, and is gone then

`--mine`
:   Your own, for all of your repositories

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions runners delete

*Not in fj.* Delete one.

`fjerb actions runners delete [OPTIONS] <ID>`

`<ID>`
:   The number before its name in the list

`-o, --org <ORG>`
:   Those of this organisation instead

`--mine`
:   Your own, for all of your repositories

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions artifacts

*Not in fj.* Files that runs left behind.

`fjerb actions artifacts [OPTIONS] <COMMAND>`

Commands: `list`, `download`, `delete`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions artifacts list

*Not in fj.* List the artifacts.

`fjerb actions artifacts list [OPTIONS] [RUN]`

`[RUN]`
:   Only those of the run with this number

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions artifacts download

*Not in fj.* Download an artifact, as a ZIP file.

`fjerb actions artifacts download [OPTIONS] <NAME>`

`<NAME>`
:   The artifact's name. If there are several, the newest one is meant

`--run <RUN>`
:   The one of the run with this number

`-o, --output <OUTPUT>`
:   The file to write. By default the artifact's name, with .zip

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions artifacts delete

*Not in fj.* Delete an artifact.

`fjerb actions artifacts delete [OPTIONS] <NAME>`

`<NAME>`
:   The artifact's name. If there are several, the newest one is meant

`--run <RUN>`
:   The one of the run with this number

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions variables

List and manage variables.

`fjerb actions variables [OPTIONS] <COMMAND>`

Commands: `list`, `create`, `delete`.

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions variables list

List variables.

`fjerb actions variables list [OPTIONS]`

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`-v, --verbose`
:   Also print owner_id and repo_id

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions variables create

Create a new variable.

`fjerb actions variables create [OPTIONS] <NAME> [DATA]`

`<NAME>`
:   The name of the new variable

`[DATA]`
:   The data to save into the variable. Omit to invoke editor

`-f, --force`
:   Override existing variables

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions variables delete

Delete a variable.

`fjerb actions variables delete [OPTIONS] <NAME>`

`<NAME>`
:   The variable to delete

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions secrets

List and manage secrets.

`fjerb actions secrets [OPTIONS] <COMMAND>`

Commands: `list`, `create`, `delete`.

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions secrets list

List secrets.

`fjerb actions secrets list [OPTIONS]`

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### actions secrets create

Create a new actions secret.

`fjerb actions secrets create [OPTIONS] <NAME> <DATA>`

`<NAME>`
:   The name of the new secret

`<DATA>`
:   The data to save into the secret

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions secrets delete

Delete an actions secret.

`fjerb actions secrets delete [OPTIONS] <NAME>`

`<NAME>`
:   The secret to delete

`-o, --org <ORG>`
:   Those of this organisation instead

    Not in fj.

`--mine`
:   Your own, for all of your repositories

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### actions dispatch

Dispatch a workflow.

`fjerb actions dispatch [OPTIONS] <NAME> <REF>`

`<NAME>`
:   Name of the workflow to dispatch

`<REF>`
:   Git revision to dispatch the workflow on

`-I, --inputs <INPUTS>`
:   Values to give as inputs to the run

`-w, --wait`
:   Wait until the run has finished, and show it. Fails when the run did

    Not in fj.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## whoami

Say who is signed in, and where.

`fjerb whoami [OPTIONS]`

Also `-r, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## auth

Sign in and out.

`fjerb auth [OPTIONS] <COMMAND>`

### auth login

Log in to an instance Opens an auth page in your browser.

`fjerb auth login [OPTIONS]`

`--add`
:   Keep who is signed in there already, as another account

    Not in fj.

`--no-browser`
:   Print the address for a browser elsewhere, and ask where it ended up

    Not in fj.

### auth logout

Deletes login info for an instance.

`fjerb auth logout [OPTIONS] <HOST>`

`<HOST>`
:   The host to sign out from, as `auth list` writes it

`-a, --account <ACCOUNT>`
:   Only this account of several

    Not in fj.

### auth add-token

Add an application token for an instance Use this if `fjerb auth login` doesn't work.

`fjerb auth add-token [OPTIONS] [TOKEN]`

`[TOKEN]`
:   The key to add. If not present, the key will be read in from stdin

`--add`
:   Keep who is signed in there already, as another account

    Not in fj.

### auth use-ssh

Enable or disable using SSH by default for certain instances.

`fjerb auth use-ssh [OPTIONS] [USE_SSH]`

`[USE_SSH]`
:   Whether to use SSH for the instance; yes when left out [possible values: true, false]

### auth list

List all instances you're currently logged into.

`fjerb auth list [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### auth accounts

*Not in fj.* List the accounts you are signed in with. \* marks the one in use.

`fjerb auth accounts [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### auth switch

*Not in fj.* Use another account of a server.

`fjerb auth switch [OPTIONS] [NAME]`

`[NAME]`
:   Its name. Without it, the other one of two

### auth create-token

*Not in fj.* Sign in with your password: it makes an access token, and keeps only that.

`fjerb auth create-token [OPTIONS] <USER>`

`<USER>`
:   Your name there

`-s, --scope <SCOPE>`
:   What it may do, such as read:repository or write:issue. Can be given several times. Without it, everything

`-n, --name <NAME>`
:   The name of the token

`--otp <OTP>`
:   The code of your second factor. It is asked for when needed

`--password-stdin`
:   Read the password from standard input

`--add`
:   Keep who is signed in there already, as another account

`--print`
:   Print the token instead of signing in with it

### auth git-credential

*Not in fj.* For git: says name and password for a server you are signed in to.

`fjerb auth git-credential [OPTIONS] <ACTION>`

`<ACTION>`
:   What git wants [possible values: get, store, erase]

### auth setup-git

*Not in fj.* Let git use your sign-ins for https addresses. For all servers, or the one of --host.

`fjerb auth setup-git [OPTIONS]`

## release

Releases and their attached files.

`fjerb release [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### release create

Create a new release.

`fjerb release create [OPTIONS] <NAME>`

`<NAME>`
:   The name of the release, which can be another one than its tag

`-T, --create-tag [<CREATE_TAG>]`
:   Create a new corresponding tag for this release. Defaults to release's name

`-t, --tag <TAG>`
:   Pre-existing tag to use

    If you need to create a new tag for this release, use `--create-tag`

`-a, --attach <ATTACH>`
:   Include a file as an attachment

    `--attach=<FILE>` will set the attachment's name to the file name `--attach=<FILE>:<ASSET>` will use the provided name for the attachment

`-b, --body [<BODY>]`
:   Text of the release body

    Using this flag without an argument will open your editor.

`-B, --branch <BRANCH>`
:   The branch or commit that `--create-tag` puts the tag on

`-d, --draft`
:   Don't publish it yet

`-p, --prerelease`
:   Mark it as not ready for production

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release edit

Edit a release's info.

`fjerb release edit [OPTIONS] <NAME>`

`<NAME>`
:   The name of the release, which can be another one than its tag

`-n, --rename <RENAME>`
:   A new name

`-t, --tag <TAG>`
:   Corresponding tag for this release

`-b, --body [<BODY>]`
:   Text of the release body

    Using this flag without an argument will open your editor.

`-d, --draft <DRAFT>`
:   Whether it's a draft, which only those who can write to the repository see

    [possible values: true, false]

`-p, --prerelease <PRERELEASE>`
:   Whether it's a prerelease, not ready for production

    [possible values: true, false]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release delete

Delete a release.

`fjerb release delete [OPTIONS] <NAME>`

`<NAME>`
:   The name of the release, which can be another one than its tag

`-t, --by-tag`
:   The name is that of the tag

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### release list

List all the releases on a repo.

`fjerb release list [OPTIONS]`

`-p, --include-prerelease`
:   Also prereleases

`-d, --include-draft`
:   Also drafts

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release view

View a release's info.

`fjerb release view [OPTIONS] <NAME>`

`<NAME>`
:   The name of the release, which can be another one than its tag

`-t, --by-tag`
:   The name is that of the tag

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release browse

Open a release in your browser.

`fjerb release browse [OPTIONS] [NAME]`

`[NAME]`
:   The name of the release. Without it, the page with all of them opens

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### release latest

*Not in fj.* Show the latest release that is neither a draft nor a prerelease.

`fjerb release latest [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release download

*Not in fj.* Download the attached files of a release, all or some.

`fjerb release download [OPTIONS] [NAME]`

`[NAME]`
:   The name of the release. Without it, the latest

`-p, --pattern <PATTERN>`
:   Only files whose names fit, with \* and ?, such as \*.tar.gz. Can be given several times

`-d, --dir <DIR>`
:   The folder to put them in

`-f, --force`
:   Replace files that are there already

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### release replace

*Not in fj.* Attach files to a release, in place of those with the same names.

`fjerb release replace [OPTIONS] <NAME> <FILES>...`

`<NAME>`
:   The name of the release

`<FILES>...`
:   The files

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release asset

Commands on a release's attached files.

`fjerb release asset [OPTIONS] <COMMAND>`

Commands: `create`, `delete`, `rename`, `download`.

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### release asset create

Create a new attachment on a release.

`fjerb release asset create [OPTIONS] <RELEASE> <PATH> [NAME]`

`<RELEASE>`
:   The name of the release

`<PATH>`
:   The file to attach

`[NAME]`
:   A name for it, instead of the file's own

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release asset delete

Remove an attachment from a release.

`fjerb release asset delete [OPTIONS] <RELEASE> <ASSET>`

`<RELEASE>`
:   The name of the release

`<ASSET>`
:   The name of the attached file

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### release asset rename

*Not in fj.* Give an attached file another name.

`fjerb release asset rename [OPTIONS] <RELEASE> <ASSET> <NEW_NAME>`

`<RELEASE>`
:   The name of the release

`<ASSET>`
:   The name of the attached file

`<NEW_NAME>`
:   Its new name

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### release asset download

Download an attached file.

`fjerb release asset download [OPTIONS] <RELEASE> <ASSET>`

`<RELEASE>`
:   The name of the release

`<ASSET>`
:   The name of the attached file

`-o, --output <OUTPUT>`
:   The file to write, instead of one with the same name here. It must not exist yet

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

## branch

*Not in fj.* Branches on the server, and their protection.

`fjerb branch [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### branch list

*Not in fj.* List the branches.

`fjerb branch list [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### branch create

*Not in fj.* Create a branch on the server.

`fjerb branch create [OPTIONS] <NAME>`

`<NAME>`
:   The name of the branch

`-f, --from <FROM>`
:   The branch, tag or commit to begin at. Without it, the main branch

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### branch delete

*Not in fj.* Delete a branch on the server.

`fjerb branch delete [OPTIONS] <NAME>`

`<NAME>`
:   The name of the branch

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### branch rename

*Not in fj.* Rename a branch on the server.

`fjerb branch rename [OPTIONS] <NAME> <NEW_NAME>`

`<NAME>`
:   The name of the branch

`<NEW_NAME>`
:   Its new name

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### branch protections

*Not in fj.* Show how the branches are protected.

`fjerb branch protections [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### branch protect

*Not in fj.* Protect a branch, or change how it is protected.

`fjerb branch protect [OPTIONS] <NAME>`

`<NAME>`
:   The branch, or a pattern such as release/\*

`-a, --approvals <APPROVALS>`
:   How many must approve a pull request

`-c, --check <CHECK>`
:   A check that must pass, by its name. Can be given several times

`-p, --push`
:   Those who may write to the repository may push to it, too

`--push-user <PUSH_USER>`
:   Only this user may push. Can be given several times

`--merge-user <MERGE_USER>`
:   Only this user may merge. Can be given several times

`--signed`
:   Commits must be signed

`--block-rejected`
:   A review that asks for changes stops the merge

`--dismiss-stale`
:   New commits take the approvals away

`--up-to-date`
:   The pull request must have everything of the branch

`--admins`
:   The rules are for administrators, too

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### branch unprotect

*Not in fj.* Take the protection away.

`fjerb branch unprotect [OPTIONS] <NAME>`

`<NAME>`
:   The branch, or a pattern such as release/\*

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

## tag

Tags.

`fjerb tag [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### tag create

Create a new tag.

`fjerb tag create [OPTIONS] <NAME>`

`<NAME>`
:   The name of the tag

`-b, --body [<BODY>]`
:   Text of the tag's message

    Using this flag without an argument will open your editor.

`-B, --branch <BRANCH>`
:   The branch or commit to put it on, instead of the default branch

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### tag delete

Delete a tag.

`fjerb tag delete [OPTIONS] <NAME>`

`<NAME>`
:   The name of the tag

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

### tag list

List all the tags on a repo.

`fjerb tag list [OPTIONS]`

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### tag view

View a tag's info.

`fjerb tag view [OPTIONS] <NAME>`

`<NAME>`
:   The name of the tag

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### tag protect

*Not in fj.* Let only some people make tags that fit a pattern.

`fjerb tag protect [OPTIONS] <PATTERN>`

`<PATTERN>`
:   For example v\*

`-u, --user <USER>`
:   A user who may. Can be given several times

`-t, --team <TEAM>`
:   A team that may. Can be given several times

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### tag protections

*Not in fj.* Show which tags are protected.

`fjerb tag protections [OPTIONS]`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### tag unprotect

*Not in fj.* Take a protection away.

`fjerb tag unprotect [OPTIONS] <ID>`

`<ID>`
:   The number before the pattern in `tag protections`

Also `-R, --remote <REMOTE>` and `-r, --repo <REPO>`: see [Which repository](#which-repository).

## user

Users, and your own profile and keys.

`fjerb user [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### user search

Search for a user by username.

`fjerb user search [OPTIONS] <QUERY>`

`<QUERY>`
:   The name to search for

`-p, --page <PAGE>`
:   Which page of the results

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user view

View a user's profile page.

`fjerb user view [OPTIONS] [USER]`

`[USER]`
:   The name of the user to view

    Omit to view your own page.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user browse

Open a user's profile page in your browser.

`fjerb user browse [OPTIONS] [USER]`

`[USER]`
:   The name of the user to open in your browser

    Omit to view your own page.

### user follow

Follow a user.

`fjerb user follow [OPTIONS] <USER>`

`<USER>`
:   The name of the user to follow

### user unfollow

Unfollow a user.

`fjerb user unfollow [OPTIONS] <USER>`

`<USER>`
:   The name of the user to unfollow

### user following

List everyone a user's follows.

`fjerb user following [OPTIONS] [USER]`

`[USER]`
:   The name of the user whose follows to list

    Omit to view your own follows.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user followers

List a user's followers.

`fjerb user followers [OPTIONS] [USER]`

`[USER]`
:   The name of the user whose followers to list

    Omit to view your own followers.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user block

Block a user.

`fjerb user block [OPTIONS] <USER>`

`<USER>`
:   The name of the user to block

### user unblock

Unblock a user.

`fjerb user unblock [OPTIONS] <USER>`

`<USER>`
:   The name of the user to unblock

### user repos

List a user's repositories.

`fjerb user repos [OPTIONS] [USER]`

`[USER]`
:   The name of the user whose repos to list

    Omit to view your own repos.

`--starred`
:   List starred repos instead of owned repos

`--sort <SORT>`
:   Method by which to sort the list

    [possible values: name, modified, created, stars, forks]

`--page <PAGE>`
:   Page of repos to get

    [default: 1]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user orgs

List the organizations a user is a member of.

`fjerb user orgs [OPTIONS] [USER]`

`[USER]`
:   The name of the user to view org membership of

    Omit to view your own orgs.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user activity

List a user's recent activity.

`fjerb user activity [OPTIONS] [USER]`

`[USER]`
:   The name of the user to view org membership of

    Omit to view your own orgs.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user edit

Edit your user settings.

`fjerb user edit [OPTIONS] <COMMAND>`

Commands: `bio`, `name`, `pronouns`, `location`, `activity`, `email`, `website`.

### user edit bio

Set your bio.

`fjerb user edit bio [OPTIONS] [CONTENT]`

`[CONTENT]`
:   The new description. Leave this out to open your editor

### user edit name

Set your full name.

`fjerb user edit name [OPTIONS] [NAME]`

`[NAME]`
:   The new name

`-u, --unset`
:   Remove your name from your profile

### user edit pronouns

Set your pronouns.

`fjerb user edit pronouns [OPTIONS] [PRONOUNS]`

`[PRONOUNS]`
:   The new pronouns

`-u, --unset`
:   Remove your pronouns from your profile

### user edit location

Set your location.

`fjerb user edit location [OPTIONS] [LOCATION]`

`[LOCATION]`
:   The new location

`-u, --unset`
:   Remove your location from your profile

### user edit activity

Set your activity visibility.

`fjerb user edit activity [OPTIONS] --visibility <VISIBILITY>`

`-v, --visibility <VISIBILITY>`
:   The visibility of your activity [possible values: hidden, public]

### user edit email

Manage the email addresses associated with your account.

`fjerb user edit email [OPTIONS]`

`-v, --visibility <VISIBILITY>`
:   Set the visibility of your email address [possible values: hidden, public]

`-a, --add <ADD>`
:   Add a new email address

`-r, --rm <RM>`
:   Remove an email address

### user edit website

Set your linked website.

`fjerb user edit website [OPTIONS] [URL]`

`[URL]`
:   Your website URL

`-u, --unset`
:   Remove your website from your profile

### user key

Manage SSH keys.

`fjerb user key [OPTIONS] <COMMAND>`

Commands: `list`, `view`, `delete`, `upload`.

### user key list

List your SSH keys.

`fjerb user key list [OPTIONS]`

`-v, --verbose`
:   Show detailed information about every key

`--for <FOR>`
:   Those of this account instead of yours

    Not in fj.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user key view

View an SSH key.

`fjerb user key view [OPTIONS] <ID>`

`<ID>`
:   The ID of the key to view as shown in `user key list`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user key delete

Delete an SSH key.

`fjerb user key delete [OPTIONS] <ID>`

`<ID>`
:   The ID of the key to delete as shown in `user key list`

`--for <FOR>`
:   For this account instead of yours. For administrators

    Not in fj.

### user key upload

Upload an SSH key.

`fjerb user key upload [OPTIONS] [KEYFILE]`

`[KEYFILE]`
:   Path to the key file or '-' to read from stdin. If omitted, will try to guess

`-t, --title <TITLE>`
:   The title of the key. If omitted, will try to guess from the file content

`-f, --force`
:   If provided, will skip checks against accidentally uploading private keys

`-r, --read-only`
:   If provided, the new key will only have read access

`--for <FOR>`
:   For this account instead of yours. For administrators

    Not in fj.

### user gpg

Manage GPG keys.

`fjerb user gpg [OPTIONS] <COMMAND>`

Commands: `list`, `view`, `delete`, `upload`, `verify`.

### user gpg list

List your GPG keys.

`fjerb user gpg list [OPTIONS]`

`-v, --verbose`
:   Show detailed information about every key

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user gpg view

View a GPG key.

`fjerb user gpg view [OPTIONS] <ID>`

`<ID>`
:   The ID of the GPG key to view as shown in `user gpg list`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user gpg delete

Delete a GPG key. This will un-verify all commits signed with that key!

`fjerb user gpg delete [OPTIONS] <ID>`

`<ID>`
:   The ID of the GPG key to delete as shown in `user gpg list`

`-f, --force`
:   Don't ask for confirmation

### user gpg upload

Upload a GPG key.

`fjerb user gpg upload [OPTIONS] <KEY>`

`<KEY>`
:   The key to add. This can be anything the GPG CLI recognizes such as an email associated with the key or the key ID

`-n, --no-verify`
:   Skip the verification step. With this disabled, you can only add keys with emails associated with your account

### user gpg verify

Verifies a GPG key You need to have the to-be-verified key installed locally in order to sign some data with it. This command requires `gpg` to be installed.

`fjerb user gpg verify [OPTIONS] <ID>`

`<ID>`
:   The ID of the GPG key to verify as shown in `user gpg list`

### user blocked

*Not in fj.* List whom you have blocked.

`fjerb user blocked [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user hooks

*Not in fj.* Webhooks for all your repositories.

`fjerb user hooks [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `edit`, `delete`.

### user hooks list

*Not in fj.* List them.

`fjerb user hooks list [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user hooks add

*Not in fj.* Add one.

`fjerb user hooks add [OPTIONS] <URL>`

`<URL>`
:   Where it goes

`-e, --event <EVENT>`
:   What it is told, such as push, create, issues, pull_request or release. Can be given several times. Without it, push

`-t, --type <TYPE>`
:   What the other side understands [default: forgejo] [possible values: forgejo, gitea, gogs, slack, discord, dingtalk, telegram, msteams, feishu, wechatwork, packagist]

`-s, --secret <SECRET>`
:   What Forgejo signs the messages with

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--form`
:   Send a form instead of JSON

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user hooks edit

*Not in fj.* Change a webhook. What you leave out stays.

`fjerb user hooks edit [OPTIONS] <ID>`

`<ID>`
:   The number before the webhook in the list

`-u, --url <URL>`
:   The new address

`-e, --event <EVENT>`
:   What it is told from now on, instead of the events that it has. Can be given several times

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`--on`
:   Switch it on

`--off`
:   Switch it off

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user hooks delete

*Not in fj.* Delete one.

`fjerb user hooks delete [OPTIONS] <ID>`

`<ID>`
:   The number before the webhook in the list

### user applications

*Not in fj.* Your OAuth applications: programs that people sign in to with their account here.

`fjerb user applications [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `edit`, `delete`.

### user applications list

*Not in fj.* List them. Their secrets aren't shown.

`fjerb user applications list [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user applications add

*Not in fj.* Add one, and print its id and its secret. The secret isn't shown again.

`fjerb user applications add [OPTIONS] --redirect <REDIRECT> <NAME>`

`<NAME>`
:   What people see when they are asked whether it may sign them in

`-r, --redirect <REDIRECT>`
:   Where Forgejo sends people back to. Can be given several times

`--public`
:   It can't keep a secret, such as a program on people's own computers

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user applications edit

*Not in fj.* Change one. What you leave out stays, but it gets a new secret, and the old one stops working.

`fjerb user applications edit [OPTIONS] <ID>`

`<ID>`
:   The number before the application in the list

`-n, --name <NAME>`
:   The new name

`-r, --redirect <REDIRECT>`
:   Where Forgejo sends people back to from now on, instead of the addresses that it has. Can be given several times

`--public`
:   It can't keep a secret, such as a program on people's own computers

`--confidential`
:   It can keep a secret, such as a server

`--new-secret`
:   Change nothing but the secret

`-y, --yes`
:   Don't ask first

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user applications delete

*Not in fj.* Delete one. Whoever signed in with it has to do without.

`fjerb user applications delete [OPTIONS] <ID>`

`<ID>`
:   The number before the application in the list

`-y, --yes`
:   Don't ask first

### user quota

*Not in fj.* Show how much space you use, and the limits.

`fjerb user quota [OPTIONS]`

`-f, --files <FILES>`
:   List what takes up space, the largest first [possible values: attachments, packages, artifacts]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### user avatar

*Not in fj.* Set or remove your picture.

`fjerb user avatar [OPTIONS] [FILE]`

`[FILE]`
:   The picture: PNG, JPEG, GIF or WebP

`-u, --unset`
:   Take it out of its milestone

## org

Organizations.

`fjerb org [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### org list

List all organizations.

`fjerb org list [OPTIONS]`

`-p, --page <PAGE>`
:   Which page of the results to view [default: 1]

`-o, --only-member-of`
:   Only list organizations you are a member of

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org view

View info about an organization.

`fjerb org view [OPTIONS] <NAME>`

`<NAME>`
:   The name of the organization to view

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org create

Create a new organization.

`fjerb org create [OPTIONS] <NAME>`

`<NAME>`
:   The username for the organization

    It can only have alphanumeric characters, dash, underscore, or period. It must start and end with an alphanumeric character, and can't have consecutive dashes, underscores, or periods.

    If you want a name that doesn't have these restrictions, see the `--full-name` option.

`-f, --full-name <FULL_NAME>`
:   The display name for the organization

    This doesn't have the restrictions the `name` argument does, and can contain any UTF-8 text.

`-d, --description <DESCRIPTION>`
:   The organization's description

`-e, --email <EMAIL>`
:   Contact email for the organization

`-l, --location <LOCATION>`
:   The organizations's location

`-w, --website <WEBSITE>`
:   The organization's website

`-v, --visibility <VISIBILITY>`
:   The visibility of the organization

    Public organizations can be viewed by anyone, limited orgs can only be viewed by logged-in users, and private orgs can only be viewed by members of that org.

    [possible values: private, limited, public]

`-a, --admin-can-change-team-access <ADMIN_CAN_CHANGE_TEAM_ACCESS>`
:   Whether the admin of a repo can change org teams' access to it

    [possible values: true, false]

`--for <FOR>`
:   For this account instead of yours. For administrators

    Not in fj.

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org edit

Edit an organization's information.

`fjerb org edit [OPTIONS] <NAME>`

`<NAME>`
:   The name of the organization to edit

    Note that this is the username, \*not\* the display name.

`-f, --full-name <FULL_NAME>`
:   The display name for the organization

    This doesn't have the restrictions the `name` argument does, and can contain any UTF-8 text.

`-d, --description <DESCRIPTION>`
:   The organization's description

`-e, --email <EMAIL>`
:   Contact email for the organization

`-l, --location <LOCATION>`
:   The organizations's location

`-w, --website <WEBSITE>`
:   The organization's website

`-v, --visibility <VISIBILITY>`
:   The visibility of the organization

    Public organizations can be viewed by anyone, limited orgs can only be viewed by logged-in users, and private orgs can only be viewed by members of that org.

    [possible values: private, limited, public]

`-a, --admin-can-change-team-access <ADMIN_CAN_CHANGE_TEAM_ACCESS>`
:   Whether the admin of a repo can change org teams' access to it

    [possible values: true, false]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org activity

Edit an organization's information.

`fjerb org activity [OPTIONS] <NAME>`

`<NAME>`
:   The name of the organization to edit

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org members

List the members of an organization.

`fjerb org members [OPTIONS] <ORG>`

`<ORG>`
:   The name of the organization to view the members of

`-p, --page <PAGE>`
:   Which page of the results to view [default: 1]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org visibility

View and change the visibility of your membership in an organization.

`fjerb org visibility [OPTIONS] <ORG>`

`<ORG>`
:   The name of the organization to view your visibility in

`-s, --set <SET>`
:   Set a new visibility for yourself [possible values: private, public]

### org team

The teams of an organization.

`fjerb org team [OPTIONS] <COMMAND>`

Commands: `list`, `view`, `create`, `edit`, `delete`, `repo`, `member`.

### org team list

View all the teams in an organization.

`fjerb org team list [OPTIONS] <ORG>`

`<ORG>`
:   The name of the organization to list the teams in

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org team view

View info about a single team.

`fjerb org team view [OPTIONS] <ORG> <NAME>`

`<ORG>`
:   The name of the organization the team is part of

`<NAME>`
:   The name of the team to view

`-p, --list-permissions`
:   Also what the team may do

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org team create

Create a new team.

`fjerb org team create [OPTIONS] <ORG> <NAME>`

`<ORG>`
:   The name of the organization to create the team in

`<NAME>`
:   The name of the new team

    This must only contain alphanumeric characters

`-c, --can-create-repos`
:   Allow members of this team to create repos in the organization

`-i, --include-all-repos`
:   Give this team access to every repo

`-A, --admin`
:   Give this team administrator abilities in the organization

`-d, --description <DESCRIPTION>`
:   A description of what the team does

`-r, --read-permissions <READ_PERMISSIONS>`
:   A comma-separated list of read permissions to give this team

    List of permissions:

    - wiki
    - ext_wiki
    - issues
    - ext_issues
    - pulls
    - projects
    - actions
    - code
    - releases
    - packages

    Alternatively, you can use `all` to allow every read permission.

`-w, --write-permissions <WRITE_PERMISSIONS>`
:   A comma-separated list of read+write permissions to give this team

    List of permissions:

    - wiki
    - ext_wiki
    - issues
    - ext_issues
    - pulls
    - projects
    - actions
    - code
    - releases
    - packages

    Alternatively, you can use `all` to allow every read+write permission

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org team edit

Edit a team's information and permissions.

`fjerb org team edit [OPTIONS] <ORG> <NAME>`

`<ORG>`
:   The name of the organization the team is in

`<NAME>`
:   The name of the team to edit

`-n, --new-name <NEW_NAME>`
:   A new name

`-c, --can-create-repos <CAN_CREATE_REPOS>`
:   Allow members of this team to create repos in the organization

    [possible values: true, false]

`-i, --include-all-repos <INCLUDE_ALL_REPOS>`
:   Give this team access to every repo

    [possible values: true, false]

`-A, --admin <ADMIN>`
:   Give this team administrator abilities in the organization

    [possible values: true, false]

`-d, --description <DESCRIPTION>`
:   A description of what the team does

`-r, --read-permissions <READ_PERMISSIONS>`
:   A comma-separated list of read permissions to give this team

    List of permissions:

    - wiki
    - ext_wiki
    - issues
    - ext_issues
    - pulls
    - projects
    - actions
    - code
    - releases
    - packages

    Alternatively, you can use `all` to allow every read permission.

`-w, --write-permissions <WRITE_PERMISSIONS>`
:   A comma-separated list of read+write permissions to give this team

    List of permissions:

    - wiki
    - ext_wiki
    - issues
    - ext_issues
    - pulls
    - projects
    - actions
    - code
    - releases
    - packages

    Alternatively, you can use `all` to allow every read+write permission

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org team delete

Delete a team from an organization Note that this does NOT delete the repos the team has!

`fjerb org team delete [OPTIONS] <ORG> <NAME>`

`<ORG>`
:   The name of the organization the team is in

`<NAME>`
:   The name of the team to delete

### org team repo

What repositories a team can access.

`fjerb org team repo [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `rm`.

### org team repo list

List all the repos this team can access.

`fjerb org team repo list [OPTIONS] <ORG> <TEAM>`

`<ORG>`
:   The name of the organization the team is in

`<TEAM>`
:   The name of the team to view the repos of

`-p, --page <PAGE>`
:   Which page of the results to view [default: 1]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org team repo add

Add access to an existing repo to a team.

`fjerb org team repo add [OPTIONS] <ORG> <TEAM> <REPO>`

`<ORG>`
:   The name of the organization the team is in

`<TEAM>`
:   The name of the team to add a repo to

`<REPO>`
:   The name of the repo to add to the team

### org team repo rm

Remove access to a repo from a team Note that this does NOT delete the repository!

`fjerb org team repo rm [OPTIONS] <ORG> <TEAM> <REPO>`

`<ORG>`
:   The name of the organization the team is in

`<TEAM>`
:   The name of the team to remove the repo from

`<REPO>`
:   The name of the repo to remove from the team

### org team member

Who is in a team.

`fjerb org team member [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `rm`.

### org team member list

List all the members of a team.

`fjerb org team member list [OPTIONS] <ORG> <TEAM>`

`<ORG>`
:   The name of the organization the team is in

`<TEAM>`
:   The name of the team to view the members of

`-p, --page <PAGE>`
:   Which page of the results to view [default: 1]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org team member add

Add someone to a team.

`fjerb org team member add [OPTIONS] <ORG> <TEAM> <USER>`

`<ORG>`
:   The name of the organization the team is in

`<TEAM>`
:   The name of the team to add a user to

`<USER>`
:   The name of the user to add to the team

### org team member rm

Remove someone from a team.

`fjerb org team member rm [OPTIONS] <ORG> <TEAM> <USER>`

`<ORG>`
:   The name of the organization the team is in

`<TEAM>`
:   The name of the team to remove the user from

`<USER>`
:   The name of the user to remove from the team

### org label

The labels that all repositories of an organization share.

`fjerb org label [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `edit`, `rm`.

### org label list

List all the issue labels an organization uses.

`fjerb org label list [OPTIONS] <ORG>`

`<ORG>`
:   The name of the organization to list the labels of

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org label add

Add a new issue label to an organization.

`fjerb org label add [OPTIONS] <ORG> <NAME> <COLOR>`

`<ORG>`
:   The name of the organization the label should be added to

`<NAME>`
:   The name of the label to add

`<COLOR>`
:   The hexcode of the label to add

`-d, --description <DESCRIPTION>`
:   A description of what the label is for

`-e, --exclusive`
:   If this label is named `{scope}/{name}`, make it exclusive with other labels with the same scope

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org label edit

Edit an issue label an organization uses.

`fjerb org label edit [OPTIONS] <ORG> <NAME>`

`<ORG>`
:   The name of the organization the label is in

`<NAME>`
:   The name of the label to edit

`-n, --new-name <NEW_NAME>`
:   Set a new name for the label

`-c, --color <COLOR>`
:   Set a new hexcode for the label

`-d, --description <DESCRIPTION>`
:   Set a description of what the label is for

`-e, --exclusive`
:   Set whether this label is exclusive with others of the same scope

`-a, --archived <ARCHIVED>`
:   Set whether this label is archived [possible values: true, false]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org label rm

Remove an issue label from an organization.

`fjerb org label rm [OPTIONS] <ORG> <LABEL>`

`<ORG>`
:   The name of the organization the label is in

`<LABEL>`
:   The name of the label to remove from the organization

### org repo

The repositories of an organization.

`fjerb org repo [OPTIONS] <COMMAND>`

Commands: `list`, `create`.

### org repo list

List all the repos owned by this organization.

`fjerb org repo list [OPTIONS] <ORG>`

`<ORG>`
:   The name of the organization to list the repos of

`-p, --page <PAGE>`
:   Which page of the results to view [default: 1]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org repo create

Create a new repository in this organization.

`fjerb org repo create [OPTIONS] <ORG> <REPO>`

`<ORG>`
:   The name of the organization to create the repo in

`<REPO>`
:   The name of the new repository

`-d, --description <DESCRIPTION>`
:   What the repository is about, in a line

`-P, --private`
:   Only those who are given access can see it

`-r, --remote <REMOTE>`
:   Creates a new remote with the given name for the new repo

`-p, --push`
:   Pushes the current branch to the default branch on the new repo

    Implies `--remote=origin` (setting remote manually overrides this)

`-S, --ssh [<SSH>]`
:   Use SSH for the new remote instead of HTTP(S)

    [possible values: true, false]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org rename

*Not in fj.* Give the organisation another name.

`fjerb org rename [OPTIONS] <ORG> <NEW_NAME>`

`<ORG>`
:   The organisation

`<NEW_NAME>`
:   Its new name

### org delete

*Not in fj.* Delete the organisation. It must have no repositories.

`fjerb org delete [OPTIONS] <ORG>`

`<ORG>`
:   The organisation

`-y, --yes`
:   Don't ask first

### org remove-member

*Not in fj.* Take somebody out of all teams of the organisation.

`fjerb org remove-member [OPTIONS] <ORG> <USER>`

`<ORG>`
:   The organisation

`<USER>`
:   The user

### org block

*Not in fj.* Block a user from an organisation.

`fjerb org block [OPTIONS] <ORG> <USER>`

`<ORG>`
:   The organisation

`<USER>`
:   The user

### org unblock

*Not in fj.* Unblock a user.

`fjerb org unblock [OPTIONS] <ORG> <USER>`

`<ORG>`
:   The organisation

`<USER>`
:   The user

### org blocked

*Not in fj.* List whom an organisation has blocked.

`fjerb org blocked [OPTIONS] <ORG>`

`<ORG>`
:   The organisation

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org hooks

*Not in fj.* Webhooks for all repositories of an organisation.

`fjerb org hooks [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `edit`, `delete`.

### org hooks list

*Not in fj.* List them.

`fjerb org hooks list [OPTIONS] <ORG>`

`<ORG>`
:   The organisation

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org hooks add

*Not in fj.* Add one.

`fjerb org hooks add [OPTIONS] <ORG> <URL>`

`<ORG>`
:   The organisation

`<URL>`
:   Where it goes

`-e, --event <EVENT>`
:   What it is told, such as push, create, issues, pull_request or release. Can be given several times. Without it, push

`-t, --type <TYPE>`
:   What the other side understands [default: forgejo] [possible values: forgejo, gitea, gogs, slack, discord, dingtalk, telegram, msteams, feishu, wechatwork, packagist]

`-s, --secret <SECRET>`
:   What Forgejo signs the messages with

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--form`
:   Send a form instead of JSON

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org hooks edit

*Not in fj.* Change a webhook. What you leave out stays.

`fjerb org hooks edit [OPTIONS] <ORG> <ID>`

`<ORG>`
:   The organisation

`<ID>`
:   The number before the webhook in the list

`-u, --url <URL>`
:   The new address

`-e, --event <EVENT>`
:   What it is told from now on, instead of the events that it has. Can be given several times

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`--on`
:   Switch it on

`--off`
:   Switch it off

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org hooks delete

*Not in fj.* Delete one.

`fjerb org hooks delete [OPTIONS] <ORG> <ID>`

`<ORG>`
:   The organisation

`<ID>`
:   The number before the webhook in the list

### org quota

*Not in fj.* Show how much space is used, and the limits.

`fjerb org quota [OPTIONS] <ORG>`

`<ORG>`
:   The organisation

`-f, --files <FILES>`
:   List what takes up space, the largest first [possible values: attachments, packages, artifacts]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### org avatar

*Not in fj.* Set or remove the picture of the organisation.

`fjerb org avatar [OPTIONS] <ORG> [FILE]`

`<ORG>`
:   The organisation

`[FILE]`
:   The picture: PNG, JPEG, GIF or WebP

`-u, --unset`
:   Take it out of its milestone

## package

*Not in fj.* Packages: what is published in the registries of the forge.

`fjerb package [OPTIONS] <COMMAND>`

`-o, --owner <OWNER>`
:   The user or organisation it belongs to. Without it, you

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### package list

*Not in fj.* List them.

`fjerb package list [OPTIONS] [QUERY]`

`[QUERY]`
:   Only names with this in them

`-t, --type <TYPE>`
:   Only of this type

`-o, --owner <OWNER>`
:   The user or organisation it belongs to. Without it, you

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### package view

*Not in fj.* Show a version and its files.

`fjerb package view [OPTIONS] <TYPE> <NAME> <VERSION>`

`<TYPE>`
:   Its type, such as generic, container, npm or debian

`<NAME>`
:   Its name

`<VERSION>`
:   The version

`-o, --owner <OWNER>`
:   The user or organisation it belongs to. Without it, you

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### package delete

*Not in fj.* Delete a version.

`fjerb package delete [OPTIONS] <TYPE> <NAME> <VERSION>`

`<TYPE>`
:   Its type, such as generic, container, npm or debian

`<NAME>`
:   Its name

`<VERSION>`
:   The version

`-y, --yes`
:   Don't ask first

`-o, --owner <OWNER>`
:   The user or organisation it belongs to. Without it, you

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### package link

*Not in fj.* Show it on the page of a repository of the same owner.

`fjerb package link [OPTIONS] <TYPE> <NAME> <REPO_NAME>`

`<TYPE>`
:   Its type, such as generic, container, npm or debian

`<NAME>`
:   Its name

`<REPO_NAME>`
:   The name of the repository

`-o, --owner <OWNER>`
:   The user or organisation it belongs to. Without it, you

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### package unlink

*Not in fj.* Take it off the page of its repository.

`fjerb package unlink [OPTIONS] <TYPE> <NAME>`

`<TYPE>`
:   Its type, such as generic, container, npm or debian

`<NAME>`
:   Its name

`-o, --owner <OWNER>`
:   The user or organisation it belongs to. Without it, you

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

## admin

*Not in fj.* For administrators: accounts, tokens, runners and tasks of the whole forge.

`fjerb admin [OPTIONS] <COMMAND>`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin users

*Not in fj.* The accounts.

`fjerb admin users [OPTIONS] <COMMAND>`

Commands: `list`, `create`, `edit`, `rename`, `delete`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin users list

*Not in fj.* List them, 50 at a time.

`fjerb admin users list [OPTIONS]`

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin users create

*Not in fj.* Make an account. Without --password-stdin its password is random, printed, and to be changed at the first sign-in.

`fjerb admin users create [OPTIONS] --email <EMAIL> <USER>`

`<USER>`
:   The name of the user

`-e, --email <EMAIL>`
:   The address for mail

`-n, --full-name <FULL_NAME>`
:   The full name

`--password-stdin`
:   Read the password from standard input

`--keep-password`
:   The random password needn't be changed at the first sign-in

`--admin`
:   Make it an administrator

`--restricted`
:   It sees only what it is a member of

`--notify`
:   Send a mail that says so

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin users edit

*Not in fj.* Change an account.

`fjerb admin users edit [OPTIONS] <USER>`

`<USER>`
:   The name of the user

`-e, --email <EMAIL>`
:   The address for mail

`-n, --full-name <FULL_NAME>`
:   The full name

`--password-stdin`
:   Read the password from standard input

`--new-password`
:   Give it a new random password, print it, and have it changed at the next sign-in

`--admin`
:   Make it an administrator

`--no-admin`
:   Make it an administrator no longer

`--lock`
:   Don't let it sign in

`--unlock`
:   Let it sign in again

`--restricted`
:   It sees only what it is a member of

`--unrestricted`
:   Take away that restriction

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin users rename

*Not in fj.* Give an account another name.

`fjerb admin users rename [OPTIONS] <USER> <NEW_NAME>`

`<USER>`
:   The name of the user

`<NEW_NAME>`
:   Its new name

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin users delete

*Not in fj.* Delete an account.

`fjerb admin users delete [OPTIONS] <USER>`

`<USER>`
:   The name of the user

`--purge`
:   With its repositories, organisations and comments

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin tokens

*Not in fj.* Access tokens of an account.

`fjerb admin tokens [OPTIONS] <COMMAND>`

Commands: `list`, `create`, `delete`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin tokens list

*Not in fj.* List them. What they are isn't shown.

`fjerb admin tokens list [OPTIONS] <USER>`

`<USER>`
:   The name of the user

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin tokens create

*Not in fj.* Make one, and print it. It isn't shown again.

`fjerb admin tokens create [OPTIONS] --scope <SCOPE> <USER> <NAME>`

`<USER>`
:   The name of the user

`<NAME>`
:   The name of the token

`-s, --scope <SCOPE>`
:   What it may do, such as read:repository or write:issue; all is everything. Can be given several times

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin tokens delete

*Not in fj.* Delete one.

`fjerb admin tokens delete [OPTIONS] <USER> <NAME>`

`<USER>`
:   The name of the user

`<NAME>`
:   The name of the token

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin orgs

*Not in fj.* List all organisations.

`fjerb admin orgs [OPTIONS]`

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin emails

*Not in fj.* List all addresses for mail, or find whose one is.

`fjerb admin emails [OPTIONS] [QUERY]`

`[QUERY]`
:   A part of the address or name

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin runners

*Not in fj.* The runners of Actions for the whole forge.

`fjerb admin runners [OPTIONS] <COMMAND>`

Commands: `list`, `jobs`, `add`, `delete`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin runners list

*Not in fj.* List them.

`fjerb admin runners list [OPTIONS]`

`-a, --all`
:   Also those of repositories, organisations and users

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin runners jobs

*Not in fj.* List the jobs that wait for a runner, with the reason, and those that run.

`fjerb admin runners jobs [OPTIONS]`

`-l, --labels <LABELS>`
:   Only jobs that a runner with these labels could do, such as docker,arm64

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin runners add

*Not in fj.* Make a new one, and print what it needs to sign in.

`fjerb admin runners add [OPTIONS] <NAME>`

`<NAME>`
:   Its name

`-d, --description <DESCRIPTION>`
:   What it is for

`--ephemeral`
:   It does one job only, and is gone then

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin runners delete

*Not in fj.* Delete one.

`fjerb admin runners delete [OPTIONS] <ID>`

`<ID>`
:   The number before its name in the list

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin hooks

*Not in fj.* Webhooks for all repositories of the forge.

`fjerb admin hooks [OPTIONS] <COMMAND>`

Commands: `list`, `add`, `edit`, `delete`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin hooks list

*Not in fj.* List them.

`fjerb admin hooks list [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin hooks add

*Not in fj.* Add one.

`fjerb admin hooks add [OPTIONS] <URL>`

`<URL>`
:   Where it goes

`-e, --event <EVENT>`
:   What it is told, such as push, create, issues, pull_request or release. Can be given several times. Without it, push

`-t, --type <TYPE>`
:   What the other side understands [default: forgejo] [possible values: forgejo, gitea, gogs, slack, discord, dingtalk, telegram, msteams, feishu, wechatwork, packagist]

`-s, --secret <SECRET>`
:   What Forgejo signs the messages with

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--form`
:   Send a form instead of JSON

`--new-repos`
:   Not for all repositories: every one that is made from now on gets its own copy. Forgejo doesn't list such a webhook, so keep its number

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin hooks edit

*Not in fj.* Change a webhook. What you leave out stays.

`fjerb admin hooks edit [OPTIONS] <ID>`

`<ID>`
:   The number before the webhook in the list

`-u, --url <URL>`
:   The new address

`-e, --event <EVENT>`
:   What it is told from now on, instead of the events that it has. Can be given several times

`-b, --branch <BRANCH>`
:   Only for branches that fit this pattern

`--authorization <AUTHORIZATION>`
:   The Authorization header to send

`--on`
:   Switch it on

`--off`
:   Switch it off

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin hooks delete

*Not in fj.* Delete one.

`fjerb admin hooks delete [OPTIONS] <ID>`

`<ID>`
:   The number before the webhook in the list

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota

*Not in fj.* How much space people and organisations may use.

`fjerb admin quota [OPTIONS] <COMMAND>`

Commands: `show`, `rules`, `groups`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota show

*Not in fj.* Show how much space somebody uses, and their limits.

`fjerb admin quota show [OPTIONS] <USER>`

`<USER>`
:   The name of the person or the organisation

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin quota rules

*Not in fj.* Rules: a limit, and what counts towards it.

`fjerb admin quota rules [OPTIONS] <COMMAND>`

Commands: `list`, `create`, `edit`, `delete`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota rules list

*Not in fj.* List them.

`fjerb admin quota rules list [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin quota rules create

*Not in fj.* Make one. It counts for nobody until it is in a group.

`fjerb admin quota rules create [OPTIONS] --limit <LIMIT> --for <FOR> <NAME>`

`<NAME>`
:   The name of the rule

`-l, --limit <LIMIT>`
:   How much is allowed, such as 500MB, 1.5GB, 2GiB, or unlimited. With 0 nothing is

`-f, --for <FOR>`
:   What counts. Given several times, the sum of them all counts [possible values: all, git:all, git:lfs, repos:all, repos:public, repos:private, assets:all, assets:attachments:all, assets:attachments:issues, assets:attachments:releases, assets:artifacts, assets:packages:all, assets:wiki]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin quota rules edit

*Not in fj.* Change one, for everybody in a group that has it.

`fjerb admin quota rules edit [OPTIONS] <NAME>`

`<NAME>`
:   The name of the rule

`-l, --limit <LIMIT>`
:   How much is allowed, such as 500MB, 1.5GB, 2GiB, or unlimited. With 0 nothing is

`-f, --for <FOR>`
:   What counts from now on, instead of what did. Given several times, the sum of them all counts [possible values: all, git:all, git:lfs, repos:all, repos:public, repos:private, assets:all, assets:attachments:all, assets:attachments:issues, assets:attachments:releases, assets:artifacts, assets:packages:all, assets:wiki]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin quota rules delete

*Not in fj.* Delete one, and take it out of every group.

`fjerb admin quota rules delete [OPTIONS] <NAME>`

`<NAME>`
:   The name of the rule

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota groups

*Not in fj.* Groups: rules, and the people and organisations they count for.

`fjerb admin quota groups [OPTIONS] <COMMAND>`

Commands: `list`, `create`, `delete`, `add-rule`, `remove-rule`, `users`, `add-user`, `remove-user`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota groups list

*Not in fj.* List them, with their rules.

`fjerb admin quota groups list [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin quota groups create

*Not in fj.* Make one.

`fjerb admin quota groups create [OPTIONS] <NAME>`

`<NAME>`
:   The name of the group

`-r, --rule <RULE>`
:   A rule that it has, which must be there already. Can be given several times

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin quota groups delete

*Not in fj.* Delete one. Its rules stay.

`fjerb admin quota groups delete [OPTIONS] <NAME>`

`<NAME>`
:   The name of the group

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota groups add-rule

*Not in fj.* Give a group another rule.

`fjerb admin quota groups add-rule [OPTIONS] <GROUP> <RULE>`

`<GROUP>`
:   The name of the group

`<RULE>`
:   The name of the rule

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota groups remove-rule

*Not in fj.* Take a rule out of a group.

`fjerb admin quota groups remove-rule [OPTIONS] <GROUP> <RULE>`

`<GROUP>`
:   The name of the group

`<RULE>`
:   The name of the rule

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota groups users

*Not in fj.* List who is in a group.

`fjerb admin quota groups users [OPTIONS] <GROUP>`

`<GROUP>`
:   The name of the group

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin quota groups add-user

*Not in fj.* Put a person or an organisation into a group. From then on only what a rule of their groups names is allowed.

`fjerb admin quota groups add-user [OPTIONS] <GROUP> <USER>`

`<GROUP>`
:   The name of the group

`<USER>`
:   The name of the person or the organisation

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin quota groups remove-user

*Not in fj.* Take a person or an organisation out of a group. Without any group the server's own limit counts.

`fjerb admin quota groups remove-user [OPTIONS] <GROUP> <USER>`

`<GROUP>`
:   The name of the group

`<USER>`
:   The name of the person or the organisation

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin cron

*Not in fj.* The tasks that Forgejo does by the clock.

`fjerb admin cron [OPTIONS] <COMMAND>`

Commands: `list`, `run`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin cron list

*Not in fj.* List them, and when they run.

`fjerb admin cron list [OPTIONS]`

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin cron run

*Not in fj.* Start one now.

`fjerb admin cron run [OPTIONS] <TASK>`

`<TASK>`
:   Its name

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin unadopted

*Not in fj.* Folders on the server that are no repository yet.

`fjerb admin unadopted [OPTIONS] <COMMAND>`

Commands: `list`, `adopt`, `delete`.

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin unadopted list

*Not in fj.* List them.

`fjerb admin unadopted list [OPTIONS] [QUERY]`

`[QUERY]`
:   Only those that fit, such as drew/\*

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### admin unadopted adopt

*Not in fj.* Make a repository of one.

`fjerb admin unadopted adopt [OPTIONS] <NAME>`

`<NAME>`
:   Owner and name, such as drew/old

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

### admin unadopted delete

*Not in fj.* Delete the files of one.

`fjerb admin unadopted delete [OPTIONS] <NAME>`

`<NAME>`
:   Owner and name, such as drew/old

`-y, --yes`
:   Don't ask first

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

## config

*Not in fj.* Settings, for you or for one repository. They are in git's settings, under fjerb.

`fjerb config [OPTIONS] <COMMAND>`

### config list

*Not in fj.* List what is set.

`fjerb config list [OPTIONS]`

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### config get

*Not in fj.* Print a setting.

`fjerb config get [OPTIONS] <NAME>`

`<NAME>`
:   host, remote, account or token-command

### config set

*Not in fj.* Change a setting. With --host, for that server only.

`fjerb config set [OPTIONS] <NAME> <VALUE>`

`<NAME>`
:   host, remote, account or token-command

`<VALUE>`
:   Its value

`-g, --global`
:   For all repositories, not only this one

### config unset

*Not in fj.* Remove a setting.

`fjerb config unset [OPTIONS] <NAME>`

`<NAME>`
:   host, remote, account or token-command

`-g, --global`
:   For all repositories, not only this one

## dashboard

*Not in fj.* Show what waits for you in all repositories: reviews, your pull requests, failing checks, issues.

`fjerb dashboard [OPTIONS]`

`-o, --owner <OWNER>`
:   Only the repositories of this user or organisation

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## notifications

*Not in fj.* What happened in the issues, pull requests and repositories that you follow.

`fjerb notifications [OPTIONS] <COMMAND>`

### notifications list

*Not in fj.* List the new ones, and those that are pinned.

`fjerb notifications list [OPTIONS]`

`-r, --repo <REPO>`
:   Only those of this repository, as [HOST/]OWNER/NAME

`-a, --all`
:   Also those that were read

`-t, --type <TYPE>`
:   Only those about this [possible values: issue, pull, commit, repository]

`--since <SINCE>`
:   From this day on, such as 2026-12-31

`--before <BEFORE>`
:   Before this day

`-p, --page <PAGE>`
:   Which page of the results [default: 1]

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### notifications count

*Not in fj.* Print how many are new.

`fjerb notifications count [OPTIONS]`

`-r, --repo <REPO>`
:   Only those of this repository, as [HOST/]OWNER/NAME

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### notifications view

*Not in fj.* Show one, with the newest comment.

`fjerb notifications view [OPTIONS] <ID>`

`<ID>`
:   The number before the title in the list

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### notifications browse

*Not in fj.* Open one in your browser, or the page with all of them.

`fjerb notifications browse [OPTIONS] [ID]`

`[ID]`
:   The number before the title in the list; without it, the page with all of them opens

### notifications read

*Not in fj.* Mark as read.

`fjerb notifications read [OPTIONS] [IDS]...`

`[IDS]...`
:   The numbers before the titles in the list

`-a, --all`
:   All that are new. What is pinned stays pinned

`-r, --repo <REPO>`
:   Only those of this repository, as [HOST/]OWNER/NAME

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### notifications unread

*Not in fj.* Mark as new again.

`fjerb notifications unread [OPTIONS] <IDS>...`

`<IDS>...`
:   The numbers before the titles in the list

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

### notifications pin

*Not in fj.* Pin: it stays in the list until it's marked as read.

`fjerb notifications pin [OPTIONS] <IDS>...`

`<IDS>...`
:   The numbers before the titles in the list

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## api

*Not in fj.* Ask Forgejo's API anything, also what has no command here.

`fjerb api [OPTIONS] <PATH>`

`<PATH>`
:   The address, such as /repos/OWNER/NAME/branches, with its ?query if it has one. {owner} and {repo} are filled in

`-X, --method <METHOD>`
:   GET, POST, PUT, PATCH, DELETE or HEAD. By default GET, or POST when something is sent

`-f, --field <FIELD>`
:   KEY=VALUE: a text to send, in the body or, with GET, in the query. Can be repeated

`-j, --json-field <JSON_FIELD>`
:   KEY=JSON: the same for a value that isn't text: a number, true, null, a list, an object. Can be repeated

`--input <INPUT>`
:   A file to send as the body; - is standard input

`-a, --all`
:   Every page of a list, as one

`-i, --include`
:   Print the status and the headers of the answer too

`-r, --repo <REPO>`
:   The repository that {owner} and {repo} stand for, as [HOST/]OWNER/NAME, instead of the one here

Also `-R, --remote <REMOTE>`: see [Which repository](#which-repository).

## version

Print the version.

`fjerb version [OPTIONS]`

`--check`
:   Checks for updates

`-v, --verbose`
:   Also how it was built, and what it calls itself to servers

Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).

## completion

Print a script that lets a shell complete commands and options.

`fjerb completion [OPTIONS] <SHELL>`

`<SHELL>`
:   The shell to make the script for [possible values: bash, elvish, fish, power-shell, zsh, nushell]

`--bin-name <BIN_NAME>`
:   The name the program is started by, when it's another one

<!-- end -->

## EXIT STATUS

`0`
:   It worked.

`1`
:   It didn't; standard error says why.

`2`
:   The command line isn't right.

## ENVIRONMENT

`FJERB_HOST`, `FJERB_TOKEN`, `FJERB_ACCOUNT`
:   Not in fj: the server, a token for it, and which account. See [Settings](#settings).

`FJ_FALLBACK_HOST`
:   The address of the Forgejo to use when nothing else says which, such as `https://codeberg.org`.

`EDITOR`
:   The editor, when git's settings don't name one.

`NO_COLOR`
:   If it's set, help and errors about the command line have no colors. `--style minimal` is for the rest.

`LC_MESSAGES`, `LANG`
:   The language on a terminal: German for `de` or `de_DE`, Chinese for `zh` or `zh_CN`, otherwise English. As in fj, `de_DE.UTF-8` is not understood and gives English. Help is in English or Chinese.

`SSL_CERT_FILE`
:   A file with the certificates to trust, instead of the system's.

`XDG_CONFIG_HOME`, `XDG_DATA_HOME`
:   Where the files below are, instead of `~/.config` and `~/.local/share`.

`GIT_ASKPASS`, `GIT_SSH_COMMAND` and others of git
:   Work as they do for git, for cloning, fetching and pushing.

## FILES

`~/.local/share/forgejo-cli/keys.json`
:   Who is signed in where, with the tokens: keep it to yourself. It's the same file as fj's, so signing in with one is signing in with both.

`~/.local/share/forgejo-cli/accounts.json`
:   Not in fj: your other accounts, with their tokens. See [Signing in](#signing-in).

`~/.gitconfig`, `.git/config`
:   The settings of `fjerb config`, and git's own. See [Settings](#settings).

`~/.config/forgejo-cli/client_ids`, `/etc/fj/client_ids`
:   For `auth login` on a Forgejo that fjerb doesn't know: a line for each, with the host and the client id of the OAuth application that was made for it. `#` begins a comment.

`~/.ssh/config`
:   `HostName` counts when finding out which host a remote is on, and `ssh` reads all of it when cloning over SSH.

fjerb needs no other programs, not even git. It uses `ssh` for SSH addresses, `gpg` for `user gpg` and a browser for what opens one, if they are there.

## DIFFERENCES FROM FJ

fjerb keeps fj's commands and adds its own. When it's started under the name `fj`, through a link, it calls itself that.

`fjerb version` says its own version, and that of the fj whose commands it has: `fjerb 0.27.0 (fj 0.7.0)`. Under the name `fj` it says `fj v0.7.0`, as fj does. `--check` looks for a newer release of fjerb on git.cons.io, or, under the name `fj`, of fj on codeberg.org.

Better, on purpose:

- Every command and option has help. In fj more than a hundred have none, and two have the wrong one.
- Where fj crashes, this doesn't: `user following`, `user followers` and `user repos` of somebody else, a missing file for `repo edit --avatar`, some lines of `user activity`, issue forms with fields that only show in the result, `issue block` and `issue depend` in Chinese when it can't tell the repository.
- `actions variables create` says that a variable exists, and `--force` replaces it. fj stops with a 409 both times.
- `repo create --push --ssh` pushes. fj creates the repository, then fails to push.
- When SSH of a forge is on another port, as in `ssh://git@example.com:2222/drew/one.git`, it still finds the web address by itself. fj takes the port for the web's, and needs `-H` or an alias.
- `org visibility --set public` shows your membership. fj hides it, whatever you ask for, and says that it's public.
- `issue create --milestone` works without a template, too. fj drops the milestone and says nothing.
- In a new repository without commits, commands about its remote work. fj stops because the branch isn't there yet.
- A forge can be below a path, as in `https://example.com/forge`. fj drops the path.
- `user orgs` says that you're in no organisation. fj prints the name of the message.
- When a server refuses something, as with a token that may not do it, you see the server's reason. fj often says only `unexpected status code 403`, or `status code 409`. If the server repeats an address with a password in it, the password is left out.
- The editor always gets the text. fj now and then opens it on an empty file, before the text is written.
- An issue form takes negative numbers, and keeps what you typed as it is instead of putting backslashes in it.
- To servers it calls itself `fjerb/0.27.0`, also under the name `fj`.
- No `Location: src/….rs` under errors.
- On a terminal, what others wrote can't command it: characters that would move the cursor, clear the screen or change the window's title are left out of titles, texts and names. fj prints them. Files, diffs and logs of runs are shown as they are, and a pipe or a file gets everything as it was written.
- `release asset download` warns when the server sent a web page instead of the file, as a check for bots does. fj saves the page and says nothing.
- `pr review list --comments` says `a.txt:^20` for a comment on line 20 that was removed. fj says `a.txt:0`.
- `pr create` pushes a branch that was never pushed. fj says that a setting wasn't found.
- When there is an open pull request from the branch already, `pr create` says which one, and how to change it.
- `pr merge` waits a moment when Forgejo doesn't know yet whether it can be merged. fj stops.
- fj needs the program `git` for a password over HTTPS. This asks git's credential helpers itself.

Other words, same meaning: errors about the network, TLS, broken JSON or YAML, and git work that fails.

## SEE ALSO

**git**(1), **ssh**(1), [Forgejo's documentation](https://forgejo.org/docs/), and [Fjerbil](https://git.cons.io/mighty-gerbils/fjerbil), where fjerb is made and where to say what's wrong with it.
