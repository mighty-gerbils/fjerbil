("fj"
 args: (("host" long: "host" short: #\H global: #t own-help: "own-help-host")
        ("cwd" long: "cwd" short: #\C type: path global: #t help: "help-arg-cwd")
        ("style" long: "style" type: (("fancy" "Use special characters, and colors") ("minimal" "No special characters and no colors. Always used in non-terminal contexts (i.e. pipes)")) own-help: "own-help-style"))
 subs: (("repo" own-about: "own-help-cmd-repo"
         subs: (("create" json: #t about: "help-cmd-repo-create"
                 args: (("repo" required: #t own-help: "own-help-repo-create-repo")
                        ("description" long: "description" short: #\d own-help: "own-help-description")
                        ("private" long: "private" short: #\P kind: flag own-help: "own-help-private")
                        ("remote" long: "remote" short: #\r help: "help-arg-repo-create-remote")
                        ("push" long: "push" short: #\p kind: flag help: "help-arg-repo-create-push" long-help: "help-arg-repo-create-push-long")
                        ("ssh" long: "ssh" short: #\S kind: maybe type: bool help: "help-arg-repo-create-ssh")
                        ("for" long: "for" own: #t own-help: "own-help-for")))
                ("fork" json: #t about: "help-cmd-repo-fork"
                 args: (("repo" required: #t type: repo own-help: "own-help-repo")
                        ("name" long: "name" own-help: "own-help-repo-fork-name")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("migrate" about: "help-cmd-repo-migrate"
                 args: (("repo" required: #t help: "help-arg-repo-migrate-repo")
                        ("[OWNER]/NAME" required: #t help: "help-arg-repo-migrate-repo" own-help: "own-help-repo-migrate-name")
                        ("mirror" long: "mirror" short: #\m kind: flag help: "help-arg-repo-migrate-mirror")
                        ("private" long: "private" short: #\p kind: flag help: "help-arg-repo-migrate-private")
                        ("include" long: "include" short: #\i type: include help: "help-arg-repo-migrate-include" long-help: "help-arg-repo-migrate-include-long")
                        ("lfs_endpoint" long: "lfs-endpoint" short: #\L type: url help: "help-arg-repo-migrate-lfs_endpoint")
                        ("service" long: "service" short: #\s type: (("git") ("github") ("gitlab") ("forgejo") ("gitea") ("gogs") ("onedev") ("gitbucket") ("codebase") ("pagure") ("bitbucket-dc")) help: "help-arg-repo-migrate-service")
                        ("token" long: "token" short: #\t kind: flag help: "help-arg-repo-migrate-token" long-help: "help-arg-repo-migrate-token-long")
                        ("login" long: "login" short: #\l kind: flag help: "help-arg-repo-migrate-login" long-help: "help-arg-repo-migrate-login-long")))
                ("view" json: #t about: "help-cmd-repo-view"
                 args: (("name" type: repo own-help: "own-help-repo-view-name")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("readme" about: "help-cmd-repo-readme"
                 args: (("name" type: repo own-help: "own-help-repo-readme-name")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("clone" about: "help-cmd-repo-clone"
                 args: (("repo" required: #t type: repo own-help: "own-help-repo")
                        ("path" type: path own-help: "own-help-repo-clone-path")
                        ("ssh" long: "ssh" short: #\S kind: maybe type: bool help: "help-arg-repo-clone-ssh")
                        ("identity_file" long: "identity-file" short: #\I type: path help: "help-arg-repo-clone-identity_file")))
                ("star" about: "help-cmd-repo-star"
                 args: (("repo" type: repo own-help: "own-help-repo")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("unstar" about: "help-cmd-repo-unstar"
                 args: (("repo" type: repo own-help: "own-help-repo")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("star-status" about: "help-cmd-repo-star_status"
                 args: (("repo" type: repo own-help: "own-help-repo")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")
                        ("list" long: "list" kind: flag conflicts: ("repo") help: "help-arg-repo-star_status-list")))
                ("watch" about: "help-cmd-repo-watch"
                 args: (("repo" type: repo own-help: "own-help-repo")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("unwatch" about: "help-cmd-repo-unwatch"
                 args: (("repo" type: repo own-help: "own-help-repo")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("watch-status" about: "help-cmd-repo-watch_status"
                 args: (("repo" type: repo own-help: "own-help-repo")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")
                        ("list" long: "list" kind: flag conflicts: ("repo") help: "help-arg-repo-watch_status-list")))
                ("delete" about: "help-cmd-repo-delete" long-about: "help-cmd-repo-delete-long"
                 args: (("repo" required: #t type: repo own-help: "own-help-repo")))
                ("browse" about: "help-cmd-repo-browse"
                 args: (("name" type: repo own-help: "own-help-repo-browse-name")
                        ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
                ("labels" about: "help-cmd-repo-labels" alias: "label"
                 args: (("repo" type: repo own-help: "own-help-repo"))
                 subs: (("view" json: #t about: "help-cmd-repo-labels-view"
                         args: (("archived" long: "archived" short: #\a kind: flag help: "help-arg-repo-labels-view-archived")))
                        ("create" json: #t about: "help-cmd-repo-labels-create"
                         args: (("name" required: #t help: "help-arg-repo-labels-create-name")
                                ("color" required: #t help: "help-arg-repo-labels-create-color")
                                ("description" long: "description" short: #\d kind: maybe help: "help-arg-repo-labels-create-description")
                                ("exclusive" long: "exclusive" short: #\e kind: flag help: "help-arg-repo-labels-create-exclusive")
                                ("archived" long: "archived" short: #\a kind: flag help: "help-arg-repo-labels-create-archived")))
                        ("delete" about: "help-cmd-repo-labels-delete"
                         args: (("id" required: #t help: "help-arg-repo-labels-delete-id")))
                        ("edit" json: #t about: "help-cmd-repo-labels-edit"
                         args: (("id" required: #t help: "help-arg-repo-labels-edit-id")
                                ("name" long: "name" short: #\n help: "help-arg-repo-labels-edit-name")
                                ("color" long: "color" short: #\c help: "help-arg-repo-labels-edit-color")
                                ("description" long: "description" short: #\d kind: maybe help: "help-arg-repo-labels-edit-description")
                                ("exclusive" long: "exclusive" short: #\e type: bool help: "help-arg-repo-labels-edit-exclusive")
                                ("archived" long: "archived" short: #\a type: bool help: "help-arg-repo-labels-edit-archived")))))
                ("edit" about: "help-cmd-repo-edit"
                 args: (("repo" type: repo own-help: "own-help-repo")
                        ("archived" long: "archived" short: #\a type: bool help: "help-arg-repo-edit-archived")
                        ("default_branch" long: "default-branch" help: "help-arg-repo-edit-default_branch")
                        ("description" long: "description" short: #\d help: "help-arg-repo-edit-description")
                        ("enable_prune" long: "enable-prune" type: bool help: "help-arg-repo-edit-enable_prune")
                        ("mirror_interval" long: "mirror-interval" help: "help-arg-repo-edit-mirror_interval")
                        ("name" long: "name" help: "help-arg-repo-edit-name")
                        ("private" long: "private" short: #\p type: bool help: "help-arg-repo-edit-private")
                        ("template" long: "template" short: #\t type: bool help: "help-arg-repo-edit-template")
                        ("website" long: "website" short: #\w help: "help-arg-repo-edit-website")
                        ("avatar" long: "avatar" short: #\A type: path help: "help-arg-repo-edit-avatar")
                        ("unset_avatar" long: "unset-avatar" short: #\u kind: flag conflicts: ("avatar") help: "help-arg-repo-edit-unset_avatar")))
                ("units" about: "help-cmd-repo-units" alias: "unit"
                 args: (("repo" type: repo own-help: "own-help-repo"))
                 subs: (("issues" about: "help-cmd-repo-units-issues" alias: "issue"
                         args: (("enable" long: "enable" short: #\e type: bool help: "help-arg-repo-units-issues-enable")))
                        ("prs" about: "help-cmd-repo-units-prs" alias: "pr"
                         args: (("enable" long: "enable" short: #\e type: bool help: "help-arg-repo-units-prs-enable")
                                ("allow_fast_forward_only_merge" long: "allow-fast-forward-only-merge" type: bool help: "help-arg-repo-units-prs-allow_fast_forward_only_merge")
                                ("allow_manual_merge" long: "allow-manual-merge" type: bool help: "help-arg-repo-units-prs-allow_manual_merge")
                                ("allow_merge_commits" long: "allow-merge-commits" type: bool help: "help-arg-repo-units-prs-allow_merge_commits")
                                ("allow_rebase" long: "allow-rebase" type: bool help: "help-arg-repo-units-prs-allow_rebase")
                                ("allow_rebase_explicit" long: "allow-rebase-explicit" type: bool help: "help-arg-repo-units-prs-allow_rebase_explicit")
                                ("allow_rebase_update" long: "allow-rebase-update" type: bool help: "help-arg-repo-units-prs-allow-rebase_update" own-help: "help-arg-repo-units-prs-allow_rebase_update")
                                ("allow_squash_merge" long: "allow-squash-merge" type: bool help: "help-arg-repo-units-prs-allow_squash_merge")
                                ("autodetect_manual_merge" long: "autodetect-manual-merge" type: bool help: "help-arg-repo-units-prs-autodetect_manual_merge")
                                ("default_allow_maintainer_edit" long: "default-allow-maintainer-edit" type: bool help: "help-arg-repo-units-prs-default_allow_maintainer_edit")
                                ("default_delete_branch_after_merge" long: "default-delete-branch-after-merge" type: bool help: "help-arg-repo-units-prs-default_delete_branch_after_merge")
                                ("default_merge_style" long: "default-merge-style" type: (("merge") ("rebase") ("rebase-merge") ("squash") ("fast-forward-only")) help: "help-arg-repo-units-prs-default_merge_style")
                                ("default_update_style" long: "default-update-style" type: (("rebase") ("merge")) help: "help-arg-repo-units-prs-default_update_style")
                                ("ignore_whitespace_conflicts" long: "ignore-whitespace-conflicts" type: bool help: "help-arg-repo-units-prs-ignore_whitespace_conflicts")))
                        ("actions" about: "help-cmd-repo-units-actions"
                         args: (("enable" long: "enable" short: #\e type: bool help: "help-arg-repo-units-actions-enable")))
                        ("wiki" about: "help-cmd-repo-units-wiki"
                         args: (("enable" long: "enable" short: #\e type: bool help: "help-arg-repo-units-wiki-enable")
                                ("branch" long: "branch" help: "help-arg-repo-units-wiki-branch")
                                ("external_url" long: "external-url" type: url help: "help-arg-repo-units-wiki-external_url" long-help: "help-arg-repo-units-wiki-external_url-long")
                                ("globally_editable" long: "globally-editable" type: bool help: "help-arg-repo-units-wiki-globally_editable")))
                        ("packages" about: "help-cmd-repo-units-packages" alias: "package"
                         args: (("enable" long: "enable" short: #\e type: bool help: "help-arg-repo-units-packages-enable")))
                        ("projects" about: "help-cmd-repo-units-projects" alias: "project"
                         args: (("enable" long: "enable" short: #\e type: bool help: "help-arg-repo-units-projects-enable")))
                        ("releases" about: "help-cmd-repo-units-releases" alias: "release"
                         args: (("enable" long: "enable" short: #\e type: bool help: "help-arg-repo-units-releases-enable")))))
                ("collaborators" own: #t own-about: "own-help-cmd-repo-collaborators"
                 args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                        ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-collaborators-list")
                        ("add" own: #t own-about: "own-help-cmd-repo-collaborators-add"
                         args: (("users" required: #t kind: many own-help: "own-help-repo-collaborators-users")
                                ("permission" long: "permission" short: #\p type: (("read") ("write") ("admin")) default: "write" own-help: "own-help-repo-collaborators-permission")))
                        ("remove" own: #t own-about: "own-help-cmd-repo-collaborators-remove"
                         args: (("users" required: #t kind: many own-help: "own-help-repo-collaborators-users")))))
                ("teams" own: #t own-about: "own-help-cmd-repo-teams"
                 args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                        ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-teams-list")
                        ("add" own: #t own-about: "own-help-cmd-repo-teams-add"
                         args: (("teams" required: #t kind: many own-help: "own-help-repo-teams-teams")))
                        ("remove" own: #t own-about: "own-help-cmd-repo-teams-remove"
                         args: (("teams" required: #t kind: many own-help: "own-help-repo-teams-teams")))))
                ("keys" own: #t own-about: "own-help-cmd-repo-keys"
                 args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                        ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-keys-list")
                        ("add" own: #t json: #t own-about: "own-help-cmd-repo-keys-add"
                         args: (("title" required: #t own-help: "own-help-repo-keys-title")
                                ("file" required: #t own-help: "own-help-repo-keys-file")
                                ("write" long: "write" short: #\w kind: flag own-help: "own-help-repo-keys-write")))
                        ("delete" own: #t own-about: "own-help-cmd-repo-keys-delete"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-keys-id")))))
                ("hooks" own: #t own-about: "own-help-cmd-repo-hooks"
                 args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                        ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-hooks-list")
                        ("add" own: #t json: #t own-about: "own-help-cmd-repo-hooks-add"
                         args: (("url" required: #t own-help: "own-help-repo-hooks-url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-repo-hooks-event")
                                ("type" long: "type" short: #\t type: (("forgejo") ("gitea") ("gogs") ("slack") ("discord") ("dingtalk") ("telegram") ("msteams") ("feishu") ("wechatwork") ("packagist")) default: "forgejo" own-help: "own-help-repo-hooks-type")
                                ("secret" long: "secret" short: #\s own-help: "own-help-repo-hooks-secret")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("form" long: "form" kind: flag own-help: "own-help-repo-hooks-form")))
                        ("edit" own: #t json: #t own-about: "own-help-cmd-repo-hooks-edit"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-hooks-id")
                                ("url" long: "url" short: #\u own-help: "own-help-more-hook_url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-more-hook_events")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("on" long: "on" kind: flag own-help: "own-help-more-on")
                                ("off" long: "off" kind: flag conflicts: ("on") own-help: "own-help-more-off")))
                        ("delete" own: #t own-about: "own-help-cmd-repo-hooks-delete"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-hooks-id")))
                        ("test" own: #t own-about: "own-help-cmd-repo-hooks-test"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-hooks-id")))))
                ("topics" own: #t own-about: "own-help-cmd-repo-topics"
                 args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                        ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-topics-list")
                        ("add" own: #t own-about: "own-help-cmd-repo-topics-add"
                         args: (("topics" required: #t kind: many own-help: "own-help-repo-topics-topics")))
                        ("remove" own: #t own-about: "own-help-cmd-repo-topics-remove"
                         args: (("topics" required: #t kind: many own-help: "own-help-repo-topics-topics")))))
                ("mirrors" own: #t own-about: "own-help-cmd-repo-mirrors"
                 args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                        ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-mirrors-list")
                        ("add" own: #t json: #t own-about: "own-help-cmd-repo-mirrors-add"
                         args: (("url" required: #t own-help: "own-help-repo-mirrors-url")
                                ("interval" long: "interval" short: #\i default: "8h0m0s" own-help: "own-help-repo-mirrors-interval")
                                ("on_commit" long: "on-commit" short: #\c kind: flag own-help: "own-help-repo-mirrors-on_commit")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-mirrors-branch")
                                ("user" long: "user" short: #\u own-help: "own-help-repo-mirrors-user")
                                ("password_file" long: "password-file" type: path own-help: "own-help-repo-mirrors-password_file")
                                ("ssh" long: "ssh" short: #\S kind: flag conflicts: ("user" "password_file") own-help: "own-help-repo-mirrors-ssh")))
                        ("delete" own: #t own-about: "own-help-cmd-repo-mirrors-delete"
                         args: (("name" required: #t own-help: "own-help-repo-mirrors-name")))
                        ("sync" own: #t own-about: "own-help-cmd-repo-mirrors-sync")
                        ("pull" own: #t own-about: "own-help-cmd-repo-mirrors-pull")))
                ("sync" own: #t own-about: "own-help-cmd-repo-sync"
                 args: (("branch" long: "branch" short: #\b own-help: "own-help-repo-branch")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("transfer" own: #t json: #t own-about: "own-help-cmd-repo-transfer"
                 args: (("new_owner" required: #t own-help: "own-help-repo-new_owner")
                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("accept-transfer" own: #t own-about: "own-help-cmd-repo-accept-transfer"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("reject-transfer" own: #t own-about: "own-help-cmd-repo-reject-transfer"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("generate" own: #t json: #t own-about: "own-help-cmd-repo-generate"
                 args: (("template" required: #t type: repo own-help: "own-help-repo-template")
                        ("new" required: #t own-help: "own-help-repo-new")
                        ("private" long: "private" short: #\P kind: flag own-help: "own-help-private")
                        ("description" long: "description" short: #\d own-help: "own-help-description")))
                ("checks" own: #t json: #t own-about: "own-help-cmd-repo-checks"
                 args: (("ref" own-help: "own-help-repo-checks-ref")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("set-check" own: #t json: #t own-about: "own-help-cmd-repo-set-check"
                 args: (("ref" required: #t own-help: "own-help-repo-checks-set_ref")
                        ("context" required: #t own-help: "own-help-repo-checks-context")
                        ("state" required: #t type: (("pending") ("success") ("warning") ("failure") ("error")) own-help: "own-help-repo-checks-state")
                        ("description" long: "description" short: #\d own-help: "own-help-repo-checks-description")
                        ("url" long: "url" short: #\u own-help: "own-help-repo-checks-url")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("commits" own: #t json: #t own-about: "own-help-cmd-repo-commits"
                 args: (("branch" long: "branch" short: #\b own-help: "own-help-repo-commits_from")
                        ("path" long: "path" own-help: "own-help-repo-commits_path")
                        ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("files" own: #t json: #t own-about: "own-help-cmd-repo-files"
                 args: (("path" own-help: "own-help-repo-path")
                        ("ref" long: "ref" short: #\b own-help: "own-help-repo-ref")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("write-file" own: #t json: #t own-about: "own-help-cmd-repo-write-file"
                 args: (("path" required: #t own-help: "own-help-more-path")
                        ("from" long: "from" short: #\f type: path own-help: "own-help-more-from")
                        ("branch" long: "branch" short: #\b own-help: "own-help-more-branch")
                        ("new_branch" long: "new-branch" short: #\B own-help: "own-help-more-new_branch")
                        ("message" long: "message" short: #\m own-help: "own-help-more-message")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("delete-file" own: #t json: #t own-about: "own-help-cmd-repo-delete-file"
                 args: (("path" required: #t own-help: "own-help-more-path")
                        ("branch" long: "branch" short: #\b own-help: "own-help-more-branch")
                        ("new_branch" long: "new-branch" short: #\B own-help: "own-help-more-new_branch")
                        ("message" long: "message" short: #\m own-help: "own-help-more-message")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("times" own: #t json: #t own-about: "own-help-cmd-repo-times"
                 args: (("user" long: "user" short: #\u own-help: "own-help-more-user")
                        ("since" long: "since" type: date own-help: "own-help-more-since")
                        ("before" long: "before" type: date own-help: "own-help-more-before")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("stargazers" own: #t json: #t own-about: "own-help-cmd-repo-stargazers"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))
                ("forks" own: #t json: #t own-about: "own-help-cmd-repo-forks"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")
                        ("remote" long: "remote" short: #\R help: "help-arg-remote")))))
        ("issue" own-about: "own-help-cmd-issue"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote"))
         subs: (("create" json: #t about: "help-cmd-issue-create"
                 args: (("title" required: #t groups: ("method") help: "help-arg-issue-create-title")
                        ("body" long: "body" conflicts: ("template") help: "help-arg-issue-create-body" long-help: "help-arg-issue-create-body-long")
                        ("body_file" long: "body-file" type: path conflicts: ("body") help: "help-arg-issue-create-body_file")
                        ("template" long: "template" help: "help-arg-issue-create-template" long-help: "help-arg-issue-create-template-long")
                        ("no_template" long: "no-template" kind: flag conflicts: ("template") help: "help-arg-issue-create-no_template" long-help: "help-arg-issue-create-no_template-long")
                        ("milestone" long: "milestone" help: "help-arg-issue-create-milestone")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-issue-create-repo")
                        ("web" long: "web" kind: flag groups: ("method") help: "help-arg-issue-create-web")))
                ("edit" about: "help-cmd-issue-edit"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-edit-issue"))
                 subs: (("title" json: #t about: "help-cmd-issue-edit-title"
                         args: (("new_title" own-help: "own-help-issue-edit-title-new_title")))
                        ("body" json: #t about: "help-cmd-issue-edit-body"
                         args: (("new_body" own-help: "own-help-issue-edit-body-new_body")))
                        ("comment" json: #t about: "help-cmd-issue-edit-comment"
                         args: (("idx" required: #t type: usize own-help: "own-help-issue-edit-comment-idx")
                                ("new_body" own-help: "own-help-issue-edit-comment-new_body")))
                        ("labels" about: "help-cmd-issue-edit-labels"
                         args: (("add" long: "add" short: #\a kind: many help: "help-arg-issue-edit-labels-add")
                                ("rm" long: "rm" short: #\r kind: many help: "help-arg-issue-edit-labels-rm")))
                        ("milestone" json: #t about: "help-cmd-issue-edit-milestone" group: one
                         args: (("new_milestone" groups: ("arg") own-help: "own-help-new_milestone")
                                ("unset" long: "unset" short: #\u kind: flag groups: ("arg") own-help: "own-help-unset")))))
                ("comment" json: #t about: "help-cmd-issue-comment"
                 args: (("issue" required: #t type: issue help: "help-arg-issue-comment-issue")
                        ("body" help: "help-arg-issue-comment-body" long-help: "help-arg-issue-comment-body-long")
                        ("body_file" long: "body-file" type: path conflicts: ("body") help: "help-arg-issue-comment-body_file")))
                ("assign" json: #t about: "help-cmd-issue-assign"
                 args: (("issue" required: #t type: issue help: "help-arg-issue-assign-issue")
                        ("users" kind: many help: "help-arg-issue-assign-users")))
                ("unassign" json: #t about: "help-cmd-issue-unassign"
                 args: (("issue" required: #t type: issue help: "help-arg-issue-unassign-issue")
                        ("users" kind: many help: "help-arg-issue-unassign-users")))
                ("reopen" own: #t json: #t own-about: "own-help-cmd-issue-reopen"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-reopen-issue")
                        ("with_msg" long: "with-msg" short: #\w kind: maybe own-help: "own-help-reopen-with_msg")))
                ("close" json: #t about: "help-cmd-issue-close"
                 args: (("issue" required: #t type: issue help: "help-arg-issue-close-issue")
                        ("with_msg" long: "with-msg" short: #\w kind: maybe help: "help-arg-issue-close-with_msg")))
                ("delete" own: #t own-about: "own-help-cmd-issue-delete"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("comment" long: "comment" short: #\c type: usize own-help: "own-help-issue-comment-idx")
                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))
                ("pin" own: #t own-about: "own-help-cmd-issue-pin"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("position" long: "position" short: #\p type: usize own-help: "own-help-issue-pin-position")))
                ("pinned" own: #t json: #t own-about: "own-help-cmd-issue-pinned"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-repo")))
                ("unpin" own: #t own-about: "own-help-cmd-issue-unpin"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")))
                ("lock" own: #t own-about: "own-help-cmd-issue-lock"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("reason" required: #t own-help: "own-help-issue-lock-reason")))
                ("unlock" own: #t own-about: "own-help-cmd-issue-unlock"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")))
                ("attach" own: #t json: #t own-about: "own-help-cmd-issue-attach"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("files" required: #t kind: many type: path own-help: "own-help-issue-attach-files")
                        ("comment" long: "comment" short: #\c type: usize own-help: "own-help-issue-comment-idx")))
                ("attachments" own: #t own-about: "own-help-cmd-issue-attachments"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-issue-attachments-list"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                                ("comment" long: "comment" short: #\c type: usize own-help: "own-help-issue-comment-idx")))
                        ("rename" own: #t json: #t own-about: "own-help-cmd-issue-attachments-rename"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                                ("name" required: #t own-help: "own-help-issue-attachments-name")
                                ("new_name" required: #t own-help: "own-help-issue-attachments-new_name")
                                ("comment" long: "comment" short: #\c type: usize own-help: "own-help-issue-comment-idx")))
                        ("delete" own: #t own-about: "own-help-cmd-issue-attachments-delete"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                                ("name" required: #t own-help: "own-help-issue-attachments-name")
                                ("comment" long: "comment" short: #\c type: usize own-help: "own-help-issue-comment-idx")))))
                ("react" own: #t json: #t own-about: "own-help-cmd-issue-react"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("reaction" own-help: "own-help-issue-react-reaction")
                        ("comment" long: "comment" short: #\c type: usize own-help: "own-help-issue-comment-idx")
                        ("rm" long: "rm" kind: flag own-help: "own-help-issue-react-rm")))
                ("due" own: #t json: #t own-about: "own-help-cmd-issue-due"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("date" type: date own-help: "own-help-issue-due-date")
                        ("unset" long: "unset" short: #\u kind: flag conflicts: ("date") own-help: "own-help-unset")))
                ("label" own: #t own-about: "own-help-cmd-issue-label"
                 args: (("issues" required: #t kind: many type: issue own-help: "own-help-issue-label-issues")
                        ("add" long: "add" short: #\a kind: many help: "help-arg-issue-edit-labels-add")
                        ("rm" long: "rm" short: #\r kind: many help: "help-arg-issue-edit-labels-rm")))
                ("subscribe" own: #t own-about: "own-help-cmd-issue-subscribe"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("user" long: "user" short: #\u own-help: "own-help-issue-subscribe-user")))
                ("subscribers" own: #t json: #t own-about: "own-help-cmd-issue-subscribers"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")))
                ("unsubscribe" own: #t own-about: "own-help-cmd-issue-unsubscribe"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("user" long: "user" short: #\u own-help: "own-help-issue-subscribe-user")))
                ("timeline" own: #t json: #t own-about: "own-help-cmd-issue-timeline"
                 args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                        ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                ("time" own: #t own-about: "own-help-cmd-issue-time"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-issue-time-list"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")))
                        ("add" own: #t json: #t own-about: "own-help-cmd-issue-time-add"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                                ("duration" required: #t own-help: "own-help-issue-time-duration")))
                        ("delete" own: #t own-about: "own-help-cmd-issue-time-delete"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")
                                ("id" required: #t type: usize own-help: "own-help-issue-time-id")))
                        ("start" own: #t own-about: "own-help-cmd-issue-time-start"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")))
                        ("stop" own: #t own-about: "own-help-cmd-issue-time-stop"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")))
                        ("cancel" own: #t own-about: "own-help-cmd-issue-time-cancel"
                         args: (("issue" required: #t type: issue own-help: "own-help-issue-any")))
                        ("running" own: #t json: #t own-about: "own-help-cmd-issue-time-running")))
                ("search" json: #t about: "help-cmd-issue-search"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-issue-search-repo")
                        ("query" own-help: "own-help-query")
                        ("labels" long: "labels" short: #\l own-help: "own-help-labels")
                        ("creator" long: "creator" short: #\c own-help: "own-help-creator")
                        ("assignee" long: "assignee" short: #\a own-help: "own-help-assignee")
                        ("state" long: "state" short: #\s type: (("open") ("closed") ("all")) help: "help-arg-issue-search-state")
                        ("page" long: "page" short: #\p default: "1" type: page conflicts: ("all") own-help: "own-help-page_number")
                        ("all" long: "all" kind: flag conflicts: ("page") help: "help-arg-issue-search-all")
                        ("milestones" long: "milestones" short: #\m help: "help-arg-issue-search-milestones")
                        ("everywhere" own: #t long: "everywhere" short: #\e kind: flag conflicts: ("repo" "creator" "assignee" "milestones") own-help: "own-help-issue-search-everywhere")
                        ("unassigned" own: #t long: "unassigned" short: #\u kind: flag conflicts: ("assignee" "page") own-help: "own-help-issue-search-unassigned")
                        ("unblocked" own: #t long: "unblocked" short: #\b kind: flag conflicts: ("page") own-help: "own-help-issue-search-unblocked")))
                ("view" json: #t about: "help-cmd-issue-view" sub-optional: #t
                 args: (("id" required: #t type: issue help: "help-arg-issue-view-issue"))
                 subs: (("body" json: #t about: "help-cmd-issue-view-body")
                        ("comment" json: #t about: "help-cmd-issue-view-comment"
                         args: (("idx" required: #t type: usize own-help: "own-help-issue-view-comment-idx")))
                        ("comments" json: #t about: "help-cmd-issue-view-comments")
                        ("assignees" json: #t about: "help-cmd-issue-view-assignees")))
                ("templates" json: #t about: "help-cmd-issue-templates"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-issue-templates-repo")))
                ("browse" about: "help-cmd-issue-browse"
                 args: (("id" required: #t type: issue own-help: "own-help-issue-browse-id")))
                ("depend" about: "help-cmd-issue-depend"
                 subs: (("add" about: "help-cmd-depend-add"
                         args: (("issue" required: #t type: issue help: "help-arg-issue-depend-add-issue")
                                ("target" kind: many type: issue help: "help-arg-depend-add-target")))
                        ("remove" about: "help-cmd-depend-remove"
                         args: (("issue" required: #t type: issue help: "help-arg-issue-depend-remove-issue")
                                ("target" kind: many type: issue help: "help-arg-depend-remove-target")))
                        ("list" json: #t about: "help-cmd-depend-list"
                         args: (("issue" required: #t type: issue help: "help-arg-issue-depend-list-issue")))))
                ("block" about: "help-cmd-issue-block"
                 subs: (("add" about: "help-cmd-block-add"
                         args: (("issue" required: #t type: issue help: "help-arg-issue-block-add-issue")
                                ("target" kind: many type: issue help: "help-arg-issue-block-add-target")))
                        ("remove" about: "help-cmd-block-remove"
                         args: (("issue" required: #t type: issue help: "help-arg-issue-block-remove-issue")
                                ("target" kind: many type: issue help: "help-arg-block-remove-target")))
                        ("list" json: #t about: "help-cmd-block-list"
                         args: (("issue" required: #t type: issue help: "help-arg-issue-block-list-issue")))))))
        ("pr" own-about: "own-help-cmd-pr"
         args: (("remote" long: "remote" short: #\R help: "help-arg-remote"))
         subs: (("search" json: #t about: "help-cmd-pr-search"
                 args: (("query" own-help: "own-help-query")
                        ("labels" long: "labels" short: #\l own-help: "own-help-labels")
                        ("creator" long: "creator" short: #\c own-help: "own-help-creator")
                        ("assignee" long: "assignee" short: #\a own-help: "own-help-assignee")
                        ("state" long: "state" short: #\s type: (("open") ("closed") ("all")) help: "help-arg-pr-search-state")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-pr-search-repo")
                        ("page" long: "page" short: #\p default: "1" type: page conflicts: ("all") own-help: "own-help-page_number")
                        ("all" long: "all" kind: flag conflicts: ("page") help: "help-arg-pr-search-all")
                        ("milestones" long: "milestones" short: #\m help: "help-arg-pr-search-milestones")))
                ("create" json: #t about: "help-cmd-pr-create"
                 args: (("base" long: "base" help: "help-arg-pr-create-base")
                        ("head" long: "head" groups: ("source") help: "help-arg-pr-create-head")
                        ("title" groups: ("web-or-cmd") help: "help-arg-pr-create-title" long-help: "help-arg-pr-create-title-long")
                        ("body" long: "body" help: "help-arg-pr-create-body" long-help: "help-arg-pr-create-body-long")
                        ("body_file" long: "body-file" type: path conflicts: ("body") own-help: "own-help-pr-create-body_file")
                        ("autofill" long: "autofill" short: #\A kind: flag alias: "fill" help: "help-arg-pr-create-autofill" long-help: "help-arg-pr-create-autofill-long")
                        ("repo" long: "repo" short: #\r type: repo help: "help-arg-pr-create-repo")
                        ("web" long: "web" short: #\w kind: flag groups: ("web-or-cmd" "web-or-agit") help: "help-arg-pr-create-web")
                        ("agit" long: "agit" short: #\a kind: flag groups: ("source" "web-or-agit") help: "help-arg-pr-create-agit")
                        ("milestone" long: "milestone" help: "help-arg-pr-create-milestone")
                        ("push" own: #t long: "push" short: #\p kind: flag conflicts: ("head" "agit") own-help: "own-help-pr-create-push")
                        ("update" own: #t long: "update" short: #\u kind: flag conflicts: ("web" "agit") own-help: "own-help-pr-create-update")))
                ("overview" own: #t json: #t own-about: "own-help-cmd-pr-overview"
                 args: (("repo" long: "repo" short: #\r type: repo help: "help-arg-pr-search-repo")
                        ("creator" long: "creator" short: #\c own-help: "own-help-creator")
                        ("base" long: "base" short: #\b own-help: "own-help-pr-overview-base")
                        ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                ("view" json: #t about: "help-cmd-pr-view" sub-optional: #t
                 args: (("id" type: issue help: "help-arg-pr-view-id"))
                 subs: (("body" json: #t about: "help-cmd-pr-view-body")
                        ("comment" json: #t about: "help-cmd-pr-view-comment"
                         args: (("idx" required: #t type: usize help: "help-arg-pr-view-comment-idx")))
                        ("comments" json: #t about: "help-cmd-pr-view-comments")
                        ("labels" json: #t about: "help-cmd-pr-view-labels")
                        ("assignees" json: #t about: "help-cmd-pr-view-assignees")
                        ("diff" about: "help-cmd-pr-view-diff"
                         args: (("patch" long: "patch" short: #\p kind: flag help: "help-arg-pr-view-diff-patch")
                                ("editor" long: "editor" short: #\e kind: flag help: "help-arg-pr-view-diff-editor")))
                        ("files" json: #t about: "help-cmd-pr-view-files")
                        ("commits" json: #t about: "help-cmd-pr-view-commits"
                         args: (("oneline" long: "oneline" short: #\o kind: flag help: "help-arg-pr-view-commits-oneline")))))
                ("status" json: #t about: "help-cmd-pr-status"
                 args: (("id" type: issue help: "help-arg-pr-status-id")
                        ("wait" long: "wait" kind: flag help: "help-arg-pr-status-wait")))
                ("checkout" about: "help-cmd-pr-checkout"
                 args: (("ID" required: #t type: pr-number help: "help-arg-pr-checkout-pr" long-help: "help-arg-pr-checkout-pr-long")
                        ("NAME" long: "branch-name" help: "help-arg-pr-checkout-branch_name" long-help: "help-arg-pr-checkout-branch_name-long")
                        ("ssh" long: "ssh" short: #\S kind: maybe type: bool help: "help-arg-pr-checkout-ssh")
                        ("identity_file" long: "identity-file" short: #\I type: path help: "help-arg-pr-checkout-identity_file")
                        ("track" own: #t long: "track" short: #\t kind: flag own-help: "own-help-pr-checkout-track")))
                ("comment" json: #t about: "help-cmd-pr-comment"
                 args: (("pr" type: issue help: "help-arg-pr-comment-pr")
                        ("body" help: "help-arg-pr-comment-body" long-help: "help-arg-pr-comment-body-long")
                        ("body_file" long: "body-file" type: path conflicts: ("body") help: "help-arg-pr-comment-body_file")))
                ("assign" json: #t about: "help-cmd-pr-assign"
                 args: (("pr" long: "pr" short: #\p type: issue own-help: "own-help-pr")
                        ("users" kind: many help: "help-arg-pr-assign-users")))
                ("unassign" json: #t about: "help-cmd-pr-unassign"
                 args: (("pr" long: "pr" short: #\p type: issue own-help: "own-help-pr")
                        ("users" kind: many help: "help-arg-pr-unassign-users")))
                ("depend" about: "help-cmd-pr-depend"
                 subs: (("add" about: "help-cmd-depend-add"
                         args: (("pr" long: "pr" short: #\p type: issue help: "help-arg-pr-depend-add-pr")
                                ("target" kind: many type: issue help: "help-arg-depend-add-target")))
                        ("remove" about: "help-cmd-depend-remove"
                         args: (("pr" long: "pr" short: #\p type: issue help: "help-arg-pr-depend-remove-pr")
                                ("target" kind: many type: issue help: "help-arg-depend-remove-target")))
                        ("list" json: #t about: "help-cmd-depend-list"
                         args: (("pr" long: "pr" short: #\p type: issue help: "help-arg-pr-depend-list-pr")))))
                ("block" about: "help-cmd-pr-block"
                 subs: (("add" about: "help-cmd-block-add"
                         args: (("pr" long: "pr" short: #\p type: issue help: "help-arg-pr-block-add-pr")
                                ("target" kind: many type: issue help: "help-arg-pr-block-add-target")))
                        ("remove" about: "help-cmd-block-remove"
                         args: (("pr" long: "pr" short: #\p type: issue help: "help-arg-pr-block-remove-pr")
                                ("target" kind: many type: issue help: "help-arg-block-remove-target")))
                        ("list" json: #t about: "help-cmd-block-list"
                         args: (("pr" long: "pr" short: #\p type: issue help: "help-arg-pr-block-list-pr")))))
                ("edit" about: "help-cmd-pr-edit"
                 args: (("pr" type: issue help: "help-arg-pr-edit-pr"))
                 subs: (("title" json: #t about: "help-cmd-pr-edit-title"
                         args: (("new_title" help: "help-arg-pr-edit-title-new_title" long-help: "help-arg-pr-edit-title-new_title-long")))
                        ("body" json: #t about: "help-cmd-pr-edit-body"
                         args: (("new_body" help: "help-arg-pr-edit-body-new_body" long-help: "help-arg-pr-edit-body-new_body-long")))
                        ("comment" json: #t about: "help-cmd-pr-edit-comment"
                         args: (("idx" required: #t type: usize help: "help-arg-pr-edit-comment-idx")
                                ("new_body" help: "help-arg-pr-edit-comment-new_body" long-help: "help-arg-pr-edit-comment-new_body-long")))
                        ("labels" about: "help-cmd-pr-edit-labels"
                         args: (("add" long: "add" short: #\a kind: many help: "help-arg-pr-edit-labels-add")
                                ("rm" long: "rm" short: #\r kind: many help: "help-arg-pr-edit-labels-rm")))
                        ("milestone" json: #t about: "help-cmd-pr-edit-milestone" group: one
                         args: (("new_milestone" groups: ("arg") own-help: "own-help-new_milestone")
                                ("unset" long: "unset" short: #\u kind: flag groups: ("arg") own-help: "own-help-unset")))))
                ("update" own: #t own-about: "own-help-cmd-pr-update"
                 args: (("pr" type: issue own-help: "own-help-pr")
                        ("rebase" long: "rebase" short: #\r kind: flag own-help: "own-help-pr-update-rebase")))
                ("reopen" own: #t json: #t own-about: "own-help-cmd-pr-reopen"
                 args: (("pr" type: issue own-help: "own-help-pr")
                        ("with_msg" long: "with-msg" short: #\w kind: maybe own-help: "own-help-reopen-with_msg")))
                ("close" json: #t about: "help-cmd-pr-close"
                 args: (("pr" type: issue help: "help-arg-pr-close-pr")
                        ("with_msg" long: "with-msg" short: #\w kind: maybe help: "help-arg-pr-close-with_msg" long-help: "help-arg-pr-close-with_msg-long")))
                ("merge" about: "help-cmd-pr-merge"
                 args: (("pr" type: issue help: "help-arg-pr-merge-pr")
                        ("method" long: "method" short: #\M type: (("merge") ("rebase") ("rebase-merge") ("squash") ("manual") ("fast-forward-only")) help: "help-arg-pr-merge-method")
                        ("delete" long: "delete" short: #\d kind: flag help: "help-arg-pr-merge-delete")
                        ("title" long: "title" short: #\t help: "help-arg-pr-merge-title")
                        ("message" long: "message" short: #\m kind: maybe help: "help-arg-pr-merge-message")
                        ("auto" own: #t long: "auto" short: #\a kind: flag own-help: "own-help-pr-merge-auto")
                        ("cancel_auto" own: #t long: "cancel-auto" kind: flag conflicts: ("auto" "method" "delete" "title" "message" "head_commit") own-help: "own-help-pr-merge-cancel_auto")
                        ("head_commit" own: #t long: "head-commit" own-help: "own-help-pr-merge-head_commit")))
                ("browse" about: "help-cmd-pr-browse"
                 args: (("id" type: issue help: "help-arg-pr-browse-id")))
                ("review" about: "help-cmd-pr-review" sub-optional: #t
                 args: (("id" type: issue help: "help-arg-pr-review-id"))
                 subs: (("list" json: #t about: "help-cmd-pr-review-list"
                         args: (("comments" long: "comments" short: #\c kind: flag help: "help-arg-pr-review-list-comments")
                                ("all" long: "all" short: #\a kind: flag help: "help-arg-pr-review-list-all")))
                        ("request" about: "help-cmd-pr-review-request" group: any
                         args: (("reviewers" kind: many help: "help-arg-pr-review-request-reviewers")
                                ("team_reviewers" long: "team" short: #\t kind: many help: "help-arg-pr-review-request-team")))
                        ("unrequest" own: #t own-about: "own-help-cmd-pr-review-unrequest" group: any
                         args: (("reviewers" kind: many own-help: "own-help-pr-review-unrequest-reviewers")
                                ("team_reviewers" long: "team" short: #\t kind: many own-help: "own-help-pr-review-unrequest-team")))
                        ("approve" own: #t json: #t own-about: "own-help-cmd-pr-review-approve"
                         args: (("body" long: "body" short: #\b kind: maybe own-help: "own-help-pr-review-body")
                                ("body_file" long: "body-file" type: path conflicts: ("body") own-help: "own-help-pr-review-body_file")
                                ("line" long: "line" short: #\l kind: many own-help: "own-help-pr-review-line")))
                        ("request-changes" own: #t json: #t own-about: "own-help-cmd-pr-review-request-changes"
                         args: (("body" long: "body" short: #\b kind: maybe own-help: "own-help-pr-review-body-changes")
                                ("body_file" long: "body-file" type: path conflicts: ("body") own-help: "own-help-pr-review-body_file")
                                ("line" long: "line" short: #\l kind: many own-help: "own-help-pr-review-line")))
                        ("comment" own: #t json: #t own-about: "own-help-cmd-pr-review-comment"
                         args: (("body" long: "body" short: #\b kind: maybe own-help: "own-help-pr-review-body-comment")
                                ("body_file" long: "body-file" type: path conflicts: ("body") own-help: "own-help-pr-review-body_file")
                                ("line" long: "line" short: #\l kind: many own-help: "own-help-pr-review-line")))
                        ("draft" own: #t json: #t own-about: "own-help-cmd-pr-review-draft"
                         args: (("body" long: "body" short: #\b kind: maybe own-help: "own-help-pr-review-body")
                                ("body_file" long: "body-file" type: path conflicts: ("body") own-help: "own-help-pr-review-body_file")
                                ("line" long: "line" short: #\l kind: many own-help: "own-help-pr-review-line")
                                ("rm" long: "rm" type: usize conflicts: ("body" "body_file" "line") own-help: "own-help-pr-review-draft-rm")
                                ("discard" long: "discard" kind: flag conflicts: ("body" "body_file" "line" "rm") own-help: "own-help-pr-review-draft-discard")))
                        ("dismiss" own: #t json: #t own-about: "own-help-cmd-pr-review-dismiss"
                         args: (("review" required: #t own-help: "own-help-pr-review-dismiss-review")
                                ("message" long: "message" short: #\m own-help: "own-help-pr-review-dismiss-message")))
                        ("undismiss" own: #t json: #t own-about: "own-help-cmd-pr-review-undismiss"
                         args: (("review" required: #t own-help: "own-help-pr-review-undismiss-review")))
                        ("delete" own: #t own-about: "own-help-cmd-pr-review-delete"
                         args: (("review" required: #t own-help: "own-help-pr-review-delete-review")))))))
        ("milestone" own-about: "own-help-cmd-milestone"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                ("repo" long: "repo" short: #\r type: repo global: #t own-help: "help-arg-repo"))
         subs: (("search" json: #t about: "help-cmd-milestone-search"
                 args: (("state" long: "state" default: "open" type: (("open") ("closed") ("all")) help: "help-arg-milestone-search-state")
                        ("title" long: "title" help: "help-arg-milestone-search-title")))
                ("create" json: #t about: "help-cmd-milestone-create"
                 args: (("title" required: #t help: "help-arg-milestone-create-title")
                        ("description" long: "description" kind: maybe help: "help-arg-milestone-create-description")
                        ("state" long: "state" required: #t type: (("open") ("closed")) help: "help-arg-milestone-create-state")))
                ("view" json: #t about: "help-cmd-milestone-view"
                 args: (("title" required: #t help: "help-arg-milestone-view-title")))
                ("edit" json: #t about: "help-cmd-milestone-edit"
                 args: (("title" required: #t help: "help-arg-milestone-edit-title")
                        ("description" long: "description" help: "help-arg-milestone-edit-description")
                        ("state" long: "state" type: (("open") ("closed")) help: "help-arg-milestone-edit-state")
                        ("new_title" long: "new-title" help: "help-arg-milestone-edit-new_title")))
                ("delete" about: "help-cmd-milestone-delete"
                 args: (("title" required: #t help: "help-arg-milestone-delete-title")))))
        ("wiki" own-about: "own-help-cmd-wiki"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
         subs: (("contents" json: #t own-about: "own-help-cmd-wiki-contents")
                ("view" json: #t own-about: "own-help-cmd-wiki-view"
                 args: (("page" required: #t own-help: "own-help-wiki-page")))
                ("clone" own-about: "own-help-cmd-wiki-clone"
                 args: (("path" long: "path" short: #\p type: path own-help: "own-help-wiki-clone-path")
                        ("ssh" long: "ssh" short: #\S kind: maybe type: bool help: "help-arg-wiki-clone-ssh")
                        ("identity_file" long: "identity-file" short: #\I type: path help: "help-arg-wiki-clone-identity_file")))
                ("browse" own-about: "own-help-cmd-wiki-browse"
                 args: (("page" required: #t own-help: "own-help-wiki-page")))
                ("create" own: #t json: #t own-about: "own-help-cmd-wiki-create"
                 args: (("title" required: #t own-help: "own-help-wiki-title")
                        ("body" long: "body" short: #\b own-help: "own-help-wiki-body")
                        ("body_file" long: "body-file" type: path conflicts: ("body") own-help: "own-help-wiki-body_file")
                        ("message" long: "message" short: #\m own-help: "own-help-wiki-message")))
                ("edit" own: #t json: #t own-about: "own-help-cmd-wiki-edit"
                 args: (("page" required: #t own-help: "own-help-wiki-page")
                        ("title" long: "title" short: #\t own-help: "own-help-wiki-new_title")
                        ("body" long: "body" short: #\b own-help: "own-help-wiki-body")
                        ("body_file" long: "body-file" type: path conflicts: ("body") own-help: "own-help-wiki-body_file")
                        ("message" long: "message" short: #\m own-help: "own-help-wiki-message")))
                ("delete" own: #t own-about: "own-help-cmd-wiki-delete"
                 args: (("page" required: #t own-help: "own-help-wiki-page")
                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))
                ("revisions" own: #t json: #t own-about: "own-help-cmd-wiki-revisions"
                 args: (("page" required: #t own-help: "own-help-wiki-page")
                        ("number" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))))
        ("actions" own-about: "own-help-cmd-actions"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
         subs: (("tasks" json: #t about: "help-cmd-actions-tasks"
                 args: (("page" long: "page" short: #\p default: "1" type: u32 help: "help-arg-actions-tasks-page")))
                ("runs" own: #t own-about: "own-help-cmd-runs"
                 subs: (("list" json: #t own-about: "own-help-cmd-runs-list"
                         args: (("status" long: "status" short: #\s type: (("success") ("failure") ("cancelled") ("skipped") ("waiting") ("running") ("blocked")) own-help: "own-help-runs-list-status")
                                ("branch" long: "branch" short: #\b own-help: "own-help-runs-list-branch")
                                ("workflow" long: "workflow" short: #\w own-help: "own-help-runs-list-workflow")
                                ("event" long: "event" short: #\e own-help: "own-help-runs-list-event")
                                ("commit" long: "commit" short: #\c own-help: "own-help-runs-list-commit")
                                ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                        ("view" json: #t own-about: "own-help-cmd-runs-view"
                         args: (("run" type: usize own-help: "own-help-run")
                                ("steps" long: "steps" short: #\s kind: flag own-help: "own-help-runs-view-steps")
                                ("wait" long: "wait" short: #\w kind: flag own-help: "own-help-runs-view-wait")))
                        ("logs" own-about: "own-help-cmd-runs-logs"
                         args: (("run" type: usize own-help: "own-help-run")
                                ("job" long: "job" short: #\j own-help: "own-help-runs-logs-job")
                                ("failed" long: "failed" kind: flag conflicts: ("job" "follow") own-help: "own-help-runs-logs-failed")
                                ("follow" long: "follow" short: #\f kind: flag own-help: "own-help-runs-logs-follow")
                                ("time" long: "time" short: #\t kind: flag own-help: "own-help-runs-logs-time")))
                        ("rerun" own-about: "own-help-cmd-runs-rerun"
                         args: (("run" type: usize own-help: "own-help-run")
                                ("job" long: "job" short: #\j own-help: "own-help-runs-rerun-job")
                                ("failed" long: "failed" kind: flag conflicts: ("job") own-help: "own-help-runs-rerun-failed")))
                        ("cancel" own-about: "own-help-cmd-runs-cancel"
                         args: (("run" required: #t type: usize own-help: "own-help-run-number")))
                        ("delete" own-about: "own-help-cmd-runs-delete"
                         args: (("run" required: #t type: usize own-help: "own-help-run-number")))
                        ("browse" own-about: "own-help-cmd-runs-browse"
                         args: (("run" type: usize own-help: "own-help-run")))))
                ("runners" own: #t own-about: "own-help-cmd-actions-runners"
                 args: (("org" long: "org" short: #\o global: #t own-help: "own-help-actions-scope-org")
                        ("mine" long: "mine" kind: flag conflicts: ("org") global: #t own-help: "own-help-actions-scope-mine"))
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-actions-runners-list"
                         args: (("all" long: "all" short: #\a kind: flag own-help: "own-help-actions-runners-all")))
                        ("jobs" own: #t json: #t own-about: "own-help-cmd-actions-runners-jobs"
                         args: (("labels" long: "labels" short: #\l own-help: "own-help-actions-runners-labels")))
                        ("add" own: #t json: #t own-about: "own-help-cmd-actions-runners-add"
                         args: (("name" required: #t own-help: "own-help-actions-runners-name")
                                ("description" long: "description" short: #\d own-help: "own-help-actions-runners-description")
                                ("ephemeral" long: "ephemeral" kind: flag own-help: "own-help-actions-runners-ephemeral")))
                        ("delete" own: #t own-about: "own-help-cmd-actions-runners-delete"
                         args: (("id" required: #t type: usize own-help: "own-help-actions-runners-id")))))
                ("artifacts" own: #t own-about: "own-help-cmd-artifacts"
                 subs: (("list" json: #t own-about: "own-help-cmd-artifacts-list"
                         args: (("run" type: usize own-help: "own-help-artifacts-list-run")
                                ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                        ("download" own-about: "own-help-cmd-artifacts-download"
                         args: (("name" required: #t own-help: "own-help-artifact-name")
                                ("run" long: "run" type: usize own-help: "own-help-artifact-run")
                                ("output" long: "output" short: #\o type: path own-help: "own-help-artifacts-download-output")))
                        ("delete" own-about: "own-help-cmd-artifacts-delete"
                         args: (("name" required: #t own-help: "own-help-artifact-name")
                                ("run" long: "run" type: usize own-help: "own-help-artifact-run")))))
                ("variables" about: "help-cmd-actions-variables"
                 args: (("org" own: #t long: "org" short: #\o global: #t own-help: "own-help-actions-scope-org")
                        ("mine" own: #t long: "mine" kind: flag conflicts: ("org") global: #t own-help: "own-help-actions-scope-mine"))
                 subs: (("list" json: #t about: "help-cmd-actions-variables-list"
                         args: (("verbose" long: "verbose" short: #\v kind: flag help: "help-arg-actions-variables-list-verbose")))
                        ("create" about: "help-cmd-actions-variables-create"
                         args: (("name" required: #t help: "help-arg-actions-variables-create-name")
                                ("data" help: "help-arg-actions-variables-create-data")
                                ("force" long: "force" short: #\f kind: flag help: "help-arg-actions-variables-create-force")))
                        ("delete" about: "help-cmd-actions-variables-delete"
                         args: (("name" required: #t help: "help-arg-actions-variables-delete-name")))))
                ("secrets" about: "help-cmd-actions-secrets"
                 args: (("org" own: #t long: "org" short: #\o global: #t own-help: "own-help-actions-scope-org")
                        ("mine" own: #t long: "mine" kind: flag conflicts: ("org") global: #t own-help: "own-help-actions-scope-mine"))
                 subs: (("list" json: #t about: "help-cmd-actions-secrets-list")
                        ("create" about: "help-cmd-actions-secrets-create"
                         args: (("name" required: #t help: "help-arg-actions-secrets-create-name")
                                ("data" required: #t help: "help-arg-actions-secrets-create-data")))
                        ("delete" about: "help-cmd-actions-secrets-delete"
                         args: (("name" required: #t help: "help-arg-actions-secrets-delete-name")))))
                ("dispatch" json: #t about: "help-cmd-actions-dispatch"
                 args: (("name" required: #t help: "help-arg-actions-dispatch-name")
                        ("ref" required: #t help: "help-arg-actions-dispatch-ref")
                        ("inputs" long: "inputs" short: #\I kind: many type: pair help: "help-arg-actions-dispatch-inputs")
                        ("wait" own: #t long: "wait" short: #\w kind: flag own-help: "own-help-more-wait")))))
        ("whoami" json: #t own-about: "own-help-cmd-whoami"
         args: (("remote" long: "remote" short: #\r own-help: "help-arg-remote")))
        ("auth" own-about: "own-help-cmd-auth"
         subs: (("login" about: "help-cmd-auth-login" long-about: "help-cmd-auth-login-long"
                 args: (("add" own: #t long: "add" kind: flag own-help: "own-help-setup-add")
                        ("no_browser" own: #t long: "no-browser" kind: flag own-help: "own-help-setup-no_browser")))
                ("logout" about: "help-cmd-auth-logout"
                 args: (("host" required: #t own-help: "own-help-auth-logout-host")
                        ("account" own: #t long: "account" short: #\a own-help: "own-help-setup-account")))
                ("add-token" about: "help-cmd-auth-add_token" long-about: "help-cmd-auth-add_token-long" alias: "add-key"
                 args: (("token" help: "help-arg-auth-add_token-token")
                        ("add" own: #t long: "add" kind: flag own-help: "own-help-setup-add")))
                ("use-ssh" about: "help-cmd-auth-use_ssh"
                 args: (("use_ssh" type: bool own-help: "own-help-auth-use_ssh")))
                ("list" json: #t about: "help-cmd-auth-list")
                ("accounts" own: #t json: #t own-about: "own-help-cmd-auth-accounts")
                ("switch" own: #t own-about: "own-help-cmd-auth-switch"
                 args: (("name" own-help: "own-help-setup-switch_name")))
                ("create-token" own: #t own-about: "own-help-cmd-auth-create-token"
                 args: (("user" required: #t own-help: "own-help-setup-user")
                        ("scope" long: "scope" short: #\s kind: many own-help: "own-help-setup-scope")
                        ("name" long: "name" short: #\n own-help: "own-help-setup-token_name")
                        ("otp" long: "otp" own-help: "own-help-setup-otp")
                        ("password_stdin" long: "password-stdin" kind: flag own-help: "own-help-setup-password_stdin2")
                        ("add" long: "add" kind: flag own-help: "own-help-setup-add")
                        ("print" long: "print" kind: flag conflicts: ("add") own-help: "own-help-setup-print")))
                ("git-credential" own: #t own-about: "own-help-cmd-auth-git-credential"
                 args: (("action" required: #t type: (("get") ("store") ("erase")) own-help: "own-help-setup-action")))
                ("setup-git" own: #t own-about: "own-help-cmd-auth-setup-git")))
        ("release" own-about: "own-help-cmd-release"
         args: (("remote" long: "remote" short: #\R global: #t own-help: "help-arg-remote")
                ("repo" long: "repo" short: #\r type: repo global: #t own-help: "help-arg-repo"))
         subs: (("create" json: #t about: "help-cmd-release-create"
                 args: (("name" required: #t own-help: "own-help-release-name")
                        ("create_tag" long: "create-tag" short: #\T kind: maybe help: "help-arg-release-create-create_tag")
                        ("tag" long: "tag" short: #\t help: "help-arg-release-create-tag" long-help: "help-arg-release-create-tag-long")
                        ("attach" long: "attach" short: #\a kind: many help: "help-arg-release-create-attach" long-help: "help-arg-release-create-attach-long")
                        ("body" long: "body" short: #\b kind: maybe help: "help-arg-release-create-body" long-help: "help-arg-release-create-body-long")
                        ("branch" long: "branch" short: #\B own-help: "own-help-release-create-branch")
                        ("draft" long: "draft" short: #\d kind: flag own-help: "own-help-release-create-draft")
                        ("prerelease" long: "prerelease" short: #\p kind: flag own-help: "own-help-release-create-prerelease")))
                ("edit" json: #t about: "help-cmd-release-edit"
                 args: (("name" required: #t own-help: "own-help-release-name")
                        ("rename" long: "rename" short: #\n own-help: "own-help-release-edit-rename")
                        ("tag" long: "tag" short: #\t help: "help-arg-release-edit-tag")
                        ("body" long: "body" short: #\b kind: maybe help: "help-arg-release-edit-body" long-help: "help-arg-release-edit-body-long")
                        ("draft" long: "draft" short: #\d type: bool own-help: "own-help-release-edit-draft")
                        ("prerelease" long: "prerelease" short: #\p type: bool own-help: "own-help-release-edit-prerelease")))
                ("delete" about: "help-cmd-release-delete"
                 args: (("name" required: #t own-help: "own-help-release-name")
                        ("by_tag" long: "by-tag" short: #\t kind: flag own-help: "own-help-release-delete-by_tag")))
                ("list" json: #t about: "help-cmd-release-list"
                 args: (("include_prerelease" long: "include-prerelease" short: #\p kind: flag own-help: "own-help-release-list-include_prerelease")
                        ("include_draft" long: "include-draft" short: #\d kind: flag own-help: "own-help-release-list-include_draft")))
                ("view" json: #t about: "help-cmd-release-view"
                 args: (("name" required: #t own-help: "own-help-release-name")
                        ("by_tag" long: "by-tag" short: #\t kind: flag own-help: "own-help-release-view-by_tag")))
                ("browse" about: "help-cmd-release-browse"
                 args: (("name" own-help: "own-help-release-browse-name")))
                ("latest" own: #t json: #t own-about: "own-help-cmd-release-latest")
                ("download" own: #t own-about: "own-help-cmd-release-download"
                 args: (("name" own-help: "own-help-release-more-release")
                        ("pattern" long: "pattern" short: #\p kind: many own-help: "own-help-release-more-pattern")
                        ("dir" long: "dir" short: #\d type: path own-help: "own-help-release-more-dir")
                        ("force" long: "force" short: #\f kind: flag own-help: "own-help-release-more-force")))
                ("replace" own: #t json: #t own-about: "own-help-cmd-release-replace"
                 args: (("name" required: #t own-help: "own-help-release-more-replace_name")
                        ("files" required: #t kind: many type: path own-help: "own-help-release-more-files")))
                ("asset" about: "help-cmd-release-asset"
                 subs: (("create" json: #t about: "help-cmd-release-asset-create"
                         args: (("release" required: #t own-help: "own-help-release-asset-release")
                                ("path" required: #t type: path own-help: "own-help-release-asset-create-path")
                                ("name" own-help: "own-help-release-asset-create-name")))
                        ("delete" about: "help-cmd-release-asset-delete"
                         args: (("release" required: #t own-help: "own-help-release-asset-release")
                                ("asset" required: #t own-help: "own-help-release-asset-asset")))
                        ("rename" own: #t json: #t own-about: "own-help-cmd-release-asset-rename"
                         args: (("release" required: #t own-help: "own-help-release-asset-release")
                                ("asset" required: #t own-help: "own-help-release-asset-asset")
                                ("new_name" required: #t own-help: "own-help-release-more-new_name")))
                        ("download" about: "help-cmd-release-asset-download"
                         args: (("release" required: #t own-help: "own-help-release-asset-release")
                                ("asset" required: #t own-help: "own-help-release-asset-asset")
                                ("output" long: "output" short: #\o type: path own-help: "own-help-release-asset-download-output")))))))
        ("branch" own: #t own-about: "own-help-cmd-branch"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
         subs: (("list" own: #t json: #t own-about: "own-help-cmd-branch-list")
                ("create" own: #t json: #t own-about: "own-help-cmd-branch-create"
                 args: (("name" required: #t own-help: "own-help-branch-name")
                        ("from" long: "from" short: #\f own-help: "own-help-branch-from")))
                ("delete" own: #t own-about: "own-help-cmd-branch-delete"
                 args: (("name" required: #t own-help: "own-help-branch-name")
                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))
                ("rename" own: #t own-about: "own-help-cmd-branch-rename"
                 args: (("name" required: #t own-help: "own-help-branch-name")
                        ("new_name" required: #t own-help: "own-help-branch-new_name")))
                ("protections" own: #t json: #t own-about: "own-help-cmd-branch-protections")
                ("protect" own: #t json: #t own-about: "own-help-cmd-branch-protect"
                 args: (("name" required: #t own-help: "own-help-branch-rule")
                        ("approvals" long: "approvals" short: #\a type: usize own-help: "own-help-branch-approvals")
                        ("check" long: "check" short: #\c kind: many own-help: "own-help-branch-check")
                        ("push" long: "push" short: #\p kind: flag own-help: "own-help-branch-push")
                        ("push_user" long: "push-user" kind: many conflicts: ("push") own-help: "own-help-branch-push_user")
                        ("merge_user" long: "merge-user" kind: many own-help: "own-help-branch-merge_user")
                        ("signed" long: "signed" kind: flag own-help: "own-help-branch-signed")
                        ("block_rejected" long: "block-rejected" kind: flag own-help: "own-help-branch-block_rejected")
                        ("dismiss_stale" long: "dismiss-stale" kind: flag own-help: "own-help-branch-dismiss_stale")
                        ("up_to_date" long: "up-to-date" kind: flag own-help: "own-help-branch-up_to_date")
                        ("admins" long: "admins" kind: flag own-help: "own-help-branch-admins")))
                ("unprotect" own: #t own-about: "own-help-cmd-branch-unprotect"
                 args: (("name" required: #t own-help: "own-help-branch-rule")))))
        ("tag" own-about: "own-help-cmd-tag"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                ("repo" long: "repo" short: #\r type: repo global: #t help: "help-arg-repo"))
         subs: (("create" json: #t about: "help-cmd-tag-create"
                 args: (("name" required: #t own-help: "own-help-tag-name")
                        ("body" long: "body" short: #\b kind: maybe help: "help-arg-tag-create-body" long-help: "help-arg-tag-create-body-long")
                        ("branch" long: "branch" short: #\B own-help: "own-help-tag-create-branch")))
                ("delete" about: "help-cmd-tag-delete"
                 args: (("name" required: #t own-help: "own-help-tag-name")))
                ("list" json: #t about: "help-cmd-tag-list"
                 args: (("page" long: "page" short: #\p default: "1" type: u32 own-help: "own-help-page_number")))
                ("view" json: #t about: "help-cmd-tag-view"
                 args: (("name" required: #t own-help: "own-help-tag-name")))
                ("protect" own: #t json: #t own-about: "own-help-cmd-tag-protect"
                 args: (("pattern" required: #t own-help: "own-help-tag-pattern")
                        ("user" long: "user" short: #\u kind: many own-help: "own-help-tag-user")
                        ("team" long: "team" short: #\t kind: many own-help: "own-help-tag-team")))
                ("protections" own: #t json: #t own-about: "own-help-cmd-tag-protections")
                ("unprotect" own: #t own-about: "own-help-cmd-tag-unprotect"
                 args: (("id" required: #t type: usize own-help: "own-help-tag-id")))))
        ("user" own-about: "own-help-cmd-user"
         args: (("remote" long: "remote" short: #\R help: "help-arg-remote"))
         subs: (("search" json: #t about: "help-cmd-user-search"
                 args: (("query" required: #t help: "help-arg-user-search-query")
                        ("page" long: "page" short: #\p type: usize own-help: "own-help-page_number")))
                ("view" json: #t about: "help-cmd-user-view"
                 args: (("user" help: "help-arg-user-view-user" long-help: "help-arg-user-view-user-long")))
                ("browse" about: "help-cmd-user-browse"
                 args: (("user" help: "help-arg-user-browse-user" long-help: "help-arg-user-browse-user-long")))
                ("follow" about: "help-cmd-user-follow"
                 args: (("user" required: #t help: "help-arg-user-follow-user")))
                ("unfollow" about: "help-cmd-user-unfollow"
                 args: (("user" required: #t help: "help-arg-user-unfollow-user")))
                ("following" json: #t about: "help-cmd-user-following"
                 args: (("user" help: "help-arg-user-following-user" long-help: "help-arg-user-following-user-long")))
                ("followers" json: #t about: "help-cmd-user-followers"
                 args: (("user" help: "help-arg-user-followers-user" long-help: "help-arg-user-followers-user-long")))
                ("block" about: "help-cmd-user-block"
                 args: (("user" required: #t help: "help-arg-user-block-user")))
                ("unblock" about: "help-cmd-user-unblock"
                 args: (("user" required: #t help: "help-arg-user-unblock-user")))
                ("repos" json: #t about: "help-cmd-user-repos"
                 args: (("user" help: "help-arg-user-repos-user" long-help: "help-arg-user-repos-user-long")
                        ("starred" long: "starred" kind: flag help: "help-arg-user-repos-starred")
                        ("sort" long: "sort" type: (("name") ("modified") ("created") ("stars") ("forks")) help: "help-arg-user-repos-sort")
                        ("page" long: "page" default: "1" type: u32 help: "help-arg-user-repos-page")))
                ("orgs" json: #t about: "help-cmd-user-orgs"
                 args: (("user" help: "help-arg-user-orgs-user" long-help: "help-arg-user-orgs-user-long")))
                ("activity" json: #t about: "help-cmd-user-activity"
                 args: (("user" help: "help-arg-user-orgs-user" long-help: "help-arg-user-orgs-user-long")))
                ("edit" about: "help-cmd-user-edit"
                 subs: (("bio" about: "help-cmd-user-edit-bio"
                         args: (("content" help: "help-arg-user-edit-bio-content")))
                        ("name" about: "help-cmd-user-edit-name"
                         args: (("name" groups: ("arg") help: "help-arg-user-edit-name-name")
                                ("unset" long: "unset" short: #\u kind: flag groups: ("arg") help: "help-arg-user-edit-name-unset")))
                        ("pronouns" about: "help-cmd-user-edit-pronouns"
                         args: (("pronouns" groups: ("arg") help: "help-arg-user-edit-pronouns-pronouns")
                                ("unset" long: "unset" short: #\u kind: flag groups: ("arg") help: "help-arg-user-edit-pronouns-unset")))
                        ("location" about: "help-cmd-user-edit-location"
                         args: (("location" groups: ("arg") help: "help-arg-user-edit-location-location")
                                ("unset" long: "unset" short: #\u kind: flag groups: ("arg") help: "help-arg-user-edit-location-unset")))
                        ("activity" about: "help-cmd-user-edit-activity"
                         args: (("visibility" long: "visibility" short: #\v required: #t type: (("hidden") ("public")) help: "help-arg-user-edit-activity-visibility")))
                        ("email" about: "help-cmd-user-edit-email"
                         args: (("visibility" long: "visibility" short: #\v type: (("hidden") ("public")) help: "help-arg-user-edit-email-visibility")
                                ("add" long: "add" short: #\a kind: many help: "help-arg-user-edit-email-add")
                                ("rm" long: "rm" short: #\r kind: many help: "help-arg-user-edit-email-rm")))
                        ("website" about: "help-cmd-user-edit-website"
                         args: (("url" groups: ("arg") help: "help-arg-user-edit-website-url")
                                ("unset" long: "unset" short: #\u kind: flag groups: ("arg") help: "help-arg-user-edit-website-unset")))))
                ("key" about: "help-cmd-user-key"
                 subs: (("list" json: #t about: "help-cmd-user-key-list"
                         args: (("verbose" long: "verbose" short: #\v kind: flag help: "help-arg-user-key-list-verbose")
                                ("for" long: "for" own: #t own-help: "own-help-user-key-for")))
                        ("view" json: #t about: "help-cmd-user-key-view"
                         args: (("id" required: #t type: i64 help: "help-arg-user-key-view-id")))
                        ("delete" about: "help-cmd-user-key-delete"
                         args: (("id" required: #t type: i64 help: "help-arg-user-key-delete-id")
                                ("for" long: "for" own: #t own-help: "own-help-for")))
                        ("upload" about: "help-cmd-user-key-upload"
                         args: (("keyfile" help: "help-arg-user-key-upload-keyfile")
                                ("title" long: "title" short: #\t help: "help-arg-user-key-upload-title")
                                ("force" long: "force" short: #\f kind: flag help: "help-arg-user-key-upload-force")
                                ("read_only" long: "read-only" short: #\r kind: flag help: "help-arg-user-key-upload-read_only")
                                ("for" long: "for" own: #t own-help: "own-help-for")))))
                ("gpg" about: "help-cmd-user-gpg"
                 subs: (("list" json: #t about: "help-cmd-user-gpg-list"
                         args: (("verbose" long: "verbose" short: #\v kind: flag help: "help-arg-user-gpg-list-verbose")))
                        ("view" json: #t about: "help-cmd-user-gpg-view"
                         args: (("id" required: #t type: i64 help: "help-arg-user-gpg-view-id")))
                        ("delete" about: "help-cmd-user-gpg-delete"
                         args: (("id" required: #t type: i64 help: "help-arg-user-gpg-delete-id")
                                ("force" long: "force" short: #\f kind: flag help: "help-arg-user-gpg-delete-force")))
                        ("upload" about: "help-cmd-user-gpg-upload"
                         args: (("key" required: #t help: "help-arg-user-gpg-upload-key")
                                ("no_verify" long: "no-verify" short: #\n kind: flag help: "help-arg-user-gpg-upload-no_verify")))
                        ("verify" about: "help-cmd-user-gpg-verify" long-about: "help-cmd-user-gpg-verify-long"
                         args: (("id" required: #t type: i64 help: "help-arg-user-gpg-verify-id")))))
                ("blocked" own: #t json: #t own-about: "own-help-cmd-user-blocked")
                ("hooks" own: #t own-about: "own-help-cmd-user-hooks"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-hooks-list")
                        ("add" own: #t json: #t own-about: "own-help-cmd-repo-hooks-add"
                         args: (("url" required: #t own-help: "own-help-repo-hooks-url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-repo-hooks-event")
                                ("type" long: "type" short: #\t type: (("forgejo") ("gitea") ("gogs") ("slack") ("discord") ("dingtalk") ("telegram") ("msteams") ("feishu") ("wechatwork") ("packagist")) default: "forgejo" own-help: "own-help-repo-hooks-type")
                                ("secret" long: "secret" short: #\s own-help: "own-help-repo-hooks-secret")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("form" long: "form" kind: flag own-help: "own-help-repo-hooks-form")))
                        ("edit" own: #t json: #t own-about: "own-help-cmd-repo-hooks-edit"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-hooks-id")
                                ("url" long: "url" short: #\u own-help: "own-help-more-hook_url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-more-hook_events")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("on" long: "on" kind: flag own-help: "own-help-more-on")
                                ("off" long: "off" kind: flag conflicts: ("on") own-help: "own-help-more-off")))
                        ("delete" own: #t own-about: "own-help-cmd-repo-hooks-delete"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-hooks-id")))))
                ("applications" own: #t own-about: "own-help-cmd-user-apps"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-user-apps-list")
                        ("add" own: #t json: #t own-about: "own-help-cmd-user-apps-add"
                         args: (("name" required: #t own-help: "own-help-apps-name")
                                ("redirect" long: "redirect" short: #\r required: #t kind: many own-help: "own-help-apps-redirect")
                                ("public" long: "public" kind: flag own-help: "own-help-apps-public")))
                        ("edit" own: #t json: #t own-about: "own-help-cmd-user-apps-edit"
                         args: (("id" required: #t type: usize own-help: "own-help-apps-id")
                                ("name" long: "name" short: #\n own-help: "own-help-apps-new_name")
                                ("redirect" long: "redirect" short: #\r kind: many own-help: "own-help-apps-new_redirect")
                                ("public" long: "public" kind: flag own-help: "own-help-apps-public")
                                ("confidential" long: "confidential" kind: flag conflicts: ("public") own-help: "own-help-apps-confidential")
                                ("new_secret" long: "new-secret" kind: flag own-help: "own-help-apps-new_secret")
                                ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))
                        ("delete" own: #t own-about: "own-help-cmd-user-apps-delete"
                         args: (("id" required: #t type: usize own-help: "own-help-apps-id")
                                ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))))
                ("quota" own: #t json: #t own-about: "own-help-cmd-user-quota"
                 args: (("files" long: "files" short: #\f type: (("attachments") ("packages") ("artifacts")) own-help: "own-help-more-files")))
                ("avatar" own: #t own-about: "own-help-cmd-user-avatar"
                 args: (("file" type: path own-help: "own-help-org-more-file")
                        ("unset" long: "unset" short: #\u kind: flag conflicts: ("file") own-help: "own-help-unset")))))
        ("org" own-about: "own-help-cmd-org"
         args: (("remote" long: "remote" short: #\R help: "help-arg-remote"))
         subs: (("list" json: #t about: "help-cmd-org-list"
                 args: (("page" long: "page" short: #\p default: "1" type: u32 help: "help-arg-org-list-page")
                        ("only_member_of" long: "only-member-of" short: #\o kind: flag conflicts: ("page") help: "help-arg-org-list-only_member_of")))
                ("view" json: #t about: "help-cmd-org-view"
                 args: (("name" required: #t help: "help-arg-org-view-name")))
                ("create" json: #t about: "help-cmd-org-create"
                 args: (("name" required: #t help: "help-arg-org-create-name" long-help: "help-arg-org-create-name-long")
                        ("full_name" long: "full-name" short: #\f help: "help-arg-org-options-full_name" long-help: "help-arg-org-options-full_name-long")
                        ("description" long: "description" short: #\d help: "help-arg-org-options-description")
                        ("email" long: "email" short: #\e help: "help-arg-org-options-email")
                        ("location" long: "location" short: #\l help: "help-arg-org-options-location")
                        ("website" long: "website" short: #\w help: "help-arg-org-options-website")
                        ("visibility" long: "visibility" short: #\v type: (("private") ("limited") ("public")) help: "help-arg-org-options-visibility" long-help: "help-arg-org-options-visibility-long")
                        ("admin_can_change_team_access" long: "admin-can-change-team-access" short: #\a type: bool help: "help-arg-org-options-admin_can_change_team_access")
                        ("for" long: "for" own: #t own-help: "own-help-for")))
                ("edit" json: #t about: "help-cmd-org-edit"
                 args: (("name" required: #t help: "help-arg-org-edit-name" long-help: "help-arg-org-edit-name-long")
                        ("full_name" long: "full-name" short: #\f help: "help-arg-org-options-full_name" long-help: "help-arg-org-options-full_name-long")
                        ("description" long: "description" short: #\d help: "help-arg-org-options-description")
                        ("email" long: "email" short: #\e help: "help-arg-org-options-email")
                        ("location" long: "location" short: #\l help: "help-arg-org-options-location")
                        ("website" long: "website" short: #\w help: "help-arg-org-options-website")
                        ("visibility" long: "visibility" short: #\v type: (("private") ("limited") ("public")) help: "help-arg-org-options-visibility" long-help: "help-arg-org-options-visibility-long")
                        ("admin_can_change_team_access" long: "admin-can-change-team-access" short: #\a type: bool help: "help-arg-org-options-admin_can_change_team_access")))
                ("activity" json: #t about: "help-cmd-org-edit"
                 args: (("name" required: #t help: "help-arg-org-edit-name")))
                ("members" json: #t about: "help-cmd-org-members"
                 args: (("org" required: #t help: "help-arg-org-members-org")
                        ("page" long: "page" short: #\p default: "1" type: u32 help: "help-arg-org-members-page")))
                ("visibility" about: "help-cmd-org-visibility"
                 args: (("org" required: #t help: "help-arg-org-visibility-org")
                        ("set" long: "set" short: #\s type: (("private") ("public")) help: "help-arg-org-visibility-set")))
                ("team" own-about: "own-help-cmd-org-team"
                 subs: (("list" json: #t about: "help-cmd-org-team-list"
                         args: (("org" required: #t help: "help-arg-org-team-list-org")))
                        ("view" json: #t about: "help-cmd-org-team-view"
                         args: (("org" required: #t help: "help-arg-org-team-view-org")
                                ("name" required: #t help: "help-arg-org-team-view-name")
                                ("list_permissions" long: "list-permissions" short: #\p kind: flag own-help: "own-help-org-team-view-list_permissions")))
                        ("create" json: #t about: "help-cmd-org-team-create"
                         args: (("org" required: #t help: "help-arg-org-team-create-org")
                                ("name" required: #t help: "help-arg-org-team-create-name" long-help: "help-arg-org-team-create-name-long")
                                ("can_create_repos" long: "can-create-repos" short: #\c kind: flag help: "help-arg-org-team-create-can_create_repos")
                                ("include_all_repos" long: "include-all-repos" short: #\i kind: flag help: "help-arg-org-team-create-include_all_repos")
                                ("admin" long: "admin" short: #\A kind: flag help: "help-arg-org-team-create-admin")
                                ("description" long: "description" short: #\d help: "help-arg-org-team-options-description")
                                ("read_permissions" long: "read-permissions" short: #\r help: "help-arg-org-team-options-read_permissions" long-help: "help-arg-org-team-options-read_permissions-long")
                                ("write_permissions" long: "write-permissions" short: #\w help: "help-arg-org-team-options-write_permissions" long-help: "help-arg-org-team-options-write_permissions-long")))
                        ("edit" json: #t about: "help-cmd-org-team-edit"
                         args: (("org" required: #t help: "help-arg-org-team-edit-org")
                                ("name" required: #t help: "help-arg-org-team-edit-name")
                                ("new_name" long: "new-name" short: #\n own-help: "own-help-org-team-edit-new_name")
                                ("can_create_repos" long: "can-create-repos" short: #\c type: bool help: "help-arg-org-team-create-can_create_repos")
                                ("include_all_repos" long: "include-all-repos" short: #\i type: bool help: "help-arg-org-team-create-include_all_repos")
                                ("admin" long: "admin" short: #\A type: bool help: "help-arg-org-team-create-admin")
                                ("description" long: "description" short: #\d help: "help-arg-org-team-options-description")
                                ("read_permissions" long: "read-permissions" short: #\r help: "help-arg-org-team-options-read_permissions" long-help: "help-arg-org-team-options-read_permissions-long")
                                ("write_permissions" long: "write-permissions" short: #\w help: "help-arg-org-team-options-write_permissions" long-help: "help-arg-org-team-options-write_permissions-long")))
                        ("delete" about: "help-cmd-org-team-delete" long-about: "help-cmd-org-team-delete-long"
                         args: (("org" required: #t help: "help-arg-org-team-delete-org")
                                ("name" required: #t help: "help-arg-org-team-delete-name")))
                        ("repo" own-about: "own-help-cmd-org-team-repo"
                         subs: (("list" json: #t about: "help-cmd-org-team-repo-list"
                                 args: (("org" required: #t help: "help-arg-org-team-repo-list-org")
                                        ("team" required: #t help: "help-arg-org-team-repo-list-team")
                                        ("page" long: "page" short: #\p default: "1" type: u32 help: "help-arg-org-team-repo-list-page")))
                                ("add" about: "help-cmd-org-team-repo-add"
                                 args: (("org" required: #t help: "help-arg-org-team-repo-add-org")
                                        ("team" required: #t help: "help-arg-org-team-repo-add-team")
                                        ("repo" required: #t help: "help-arg-org-team-repo-add-repo")))
                                ("rm" about: "help-cmd-org-team-repo-rm" long-about: "help-cmd-org-team-repo-rm-long"
                                 args: (("org" required: #t help: "help-arg-org-team-repo-rm-org")
                                        ("team" required: #t help: "help-arg-org-team-repo-rm-team")
                                        ("repo" required: #t help: "help-arg-org-team-repo-rm-repo")))))
                        ("member" own-about: "own-help-cmd-org-team-member"
                         subs: (("list" json: #t about: "help-cmd-org-team-member-list"
                                 args: (("org" required: #t help: "help-arg-org-team-member-list-org")
                                        ("team" required: #t help: "help-arg-org-team-member-list-team")
                                        ("page" long: "page" short: #\p default: "1" type: u32 help: "help-arg-org-team-member-list-page")))
                                ("add" about: "help-cmd-org-team-member-add"
                                 args: (("org" required: #t help: "help-arg-org-team-member-add-org")
                                        ("team" required: #t help: "help-arg-org-team-member-add-team")
                                        ("user" required: #t help: "help-arg-org-team-member-add-user")))
                                ("rm" about: "help-cmd-org-team-member-rm"
                                 args: (("org" required: #t help: "help-arg-org-team-member-rm-org")
                                        ("team" required: #t help: "help-arg-org-team-member-rm-team")
                                        ("user" required: #t help: "help-arg-org-team-member-rm-user")))))))
                ("label" own-about: "own-help-cmd-org-label"
                 subs: (("list" json: #t about: "help-cmd-org-label-list"
                         args: (("org" required: #t help: "help-arg-org-label-list-org")))
                        ("add" json: #t about: "help-cmd-org-label-add"
                         args: (("org" required: #t help: "help-arg-org-label-add-org")
                                ("name" required: #t help: "help-arg-org-label-add-name")
                                ("color" required: #t help: "help-arg-org-label-add-color")
                                ("description" long: "description" short: #\d help: "help-arg-org-label-add-description")
                                ("exclusive" long: "exclusive" short: #\e kind: flag help: "help-arg-org-label-add-exclusive")))
                        ("edit" json: #t about: "help-cmd-org-label-edit"
                         args: (("org" required: #t help: "help-arg-org-label-edit-org")
                                ("name" required: #t help: "help-arg-org-label-edit-name")
                                ("new_name" long: "new-name" short: #\n help: "help-arg-org-label-edit-new_name")
                                ("color" long: "color" short: #\c help: "help-arg-org-label-edit-color")
                                ("description" long: "description" short: #\d help: "help-arg-org-label-edit-description")
                                ("exclusive" long: "exclusive" short: #\e kind: flag help: "help-arg-org-label-edit-exclusive")
                                ("archived" long: "archived" short: #\a type: bool help: "help-arg-org-label-edit-archived")))
                        ("rm" about: "help-cmd-org-label-rm"
                         args: (("org" required: #t help: "help-arg-org-label-rm-org")
                                ("label" required: #t help: "help-arg-org-label-rm-label")))))
                ("repo" own-about: "own-help-cmd-org-repo"
                 subs: (("list" json: #t about: "help-cmd-org-repo-list"
                         args: (("org" required: #t help: "help-arg-org-repo-list-org")
                                ("page" long: "page" short: #\p default: "1" type: u32 help: "help-arg-org-repo-list-page")))
                        ("create" json: #t about: "help-cmd-org-repo-create"
                         args: (("org" required: #t help: "help-arg-org-repo-create-org")
                                ("repo" required: #t own-help: "own-help-org-repo-create-repo")
                                ("description" long: "description" short: #\d own-help: "own-help-description")
                                ("private" long: "private" short: #\P kind: flag own-help: "own-help-private")
                                ("remote" long: "remote" short: #\r help: "help-arg-repo-create-remote")
                                ("push" long: "push" short: #\p kind: flag help: "help-arg-repo-create-push" long-help: "help-arg-repo-create-push-long")
                                ("ssh" long: "ssh" short: #\S kind: maybe type: bool help: "help-arg-repo-create-ssh")))))
                ("rename" own: #t own-about: "own-help-cmd-org-rename"
                 args: (("org" required: #t own-help: "own-help-org-more-org")
                        ("new_name" required: #t own-help: "own-help-org-more-new_name")))
                ("delete" own: #t own-about: "own-help-cmd-org-delete"
                 args: (("org" required: #t own-help: "own-help-org-more-org")
                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))
                ("remove-member" own: #t own-about: "own-help-cmd-org-remove-member"
                 args: (("org" required: #t own-help: "own-help-org-more-org")
                        ("user" required: #t own-help: "own-help-org-more-user")))
                ("block" own: #t own-about: "own-help-cmd-org-block"
                 args: (("org" required: #t own-help: "own-help-org-more-org")
                        ("user" required: #t own-help: "own-help-org-more-user")))
                ("unblock" own: #t own-about: "own-help-cmd-org-unblock"
                 args: (("org" required: #t own-help: "own-help-org-more-org")
                        ("user" required: #t own-help: "own-help-org-more-user")))
                ("blocked" own: #t json: #t own-about: "own-help-cmd-org-blocked"
                 args: (("org" required: #t own-help: "own-help-org-more-org")))
                ("hooks" own: #t own-about: "own-help-cmd-org-hooks"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-hooks-list"
                         args: (("org" required: #t own-help: "own-help-org-more-org")))
                        ("add" own: #t json: #t own-about: "own-help-cmd-repo-hooks-add"
                         args: (("org" required: #t own-help: "own-help-org-more-org")
                                ("url" required: #t own-help: "own-help-repo-hooks-url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-repo-hooks-event")
                                ("type" long: "type" short: #\t type: (("forgejo") ("gitea") ("gogs") ("slack") ("discord") ("dingtalk") ("telegram") ("msteams") ("feishu") ("wechatwork") ("packagist")) default: "forgejo" own-help: "own-help-repo-hooks-type")
                                ("secret" long: "secret" short: #\s own-help: "own-help-repo-hooks-secret")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("form" long: "form" kind: flag own-help: "own-help-repo-hooks-form")))
                        ("edit" own: #t json: #t own-about: "own-help-cmd-repo-hooks-edit"
                         args: (("org" required: #t own-help: "own-help-org-more-org")
                                ("id" required: #t type: usize own-help: "own-help-repo-hooks-id")
                                ("url" long: "url" short: #\u own-help: "own-help-more-hook_url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-more-hook_events")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("on" long: "on" kind: flag own-help: "own-help-more-on")
                                ("off" long: "off" kind: flag conflicts: ("on") own-help: "own-help-more-off")))
                        ("delete" own: #t own-about: "own-help-cmd-repo-hooks-delete"
                         args: (("org" required: #t own-help: "own-help-org-more-org")
                                ("id" required: #t type: usize own-help: "own-help-repo-hooks-id")))))
                ("quota" own: #t json: #t own-about: "own-help-cmd-org-quota"
                 args: (("org" required: #t own-help: "own-help-more-org")
                        ("files" long: "files" short: #\f type: (("attachments") ("packages") ("artifacts")) own-help: "own-help-more-files")))
                ("avatar" own: #t own-about: "own-help-cmd-org-avatar"
                 args: (("org" required: #t own-help: "own-help-org-more-org")
                        ("file" type: path own-help: "own-help-org-more-file")
                        ("unset" long: "unset" short: #\u kind: flag conflicts: ("file") own-help: "own-help-unset")))))
        ("package" own: #t own-about: "own-help-cmd-package"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote")
                ("owner" long: "owner" short: #\o global: #t own-help: "own-help-package-owner"))
         subs: (("list" own: #t json: #t own-about: "own-help-cmd-package-list"
                 args: (("query" own-help: "own-help-package-query")
                        ("type" long: "type" short: #\t own-help: "own-help-package-of_type")
                        ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                ("view" own: #t json: #t own-about: "own-help-cmd-package-view"
                 args: (("type" required: #t own-help: "own-help-package-type")
                        ("name" required: #t own-help: "own-help-package-name")
                        ("version" required: #t own-help: "own-help-package-version")))
                ("delete" own: #t own-about: "own-help-cmd-package-delete"
                 args: (("type" required: #t own-help: "own-help-package-type")
                        ("name" required: #t own-help: "own-help-package-name")
                        ("version" required: #t own-help: "own-help-package-version")
                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))
                ("link" own: #t own-about: "own-help-cmd-package-link"
                 args: (("type" required: #t own-help: "own-help-package-type")
                        ("name" required: #t own-help: "own-help-package-name")
                        ("repo_name" required: #t own-help: "own-help-package-repo_name")))
                ("unlink" own: #t own-about: "own-help-cmd-package-unlink"
                 args: (("type" required: #t own-help: "own-help-package-type")
                        ("name" required: #t own-help: "own-help-package-name")))))
        ("admin" own: #t own-about: "own-help-cmd-admin"
         args: (("remote" long: "remote" short: #\R global: #t help: "help-arg-remote"))
         subs: (("users" own: #t own-about: "own-help-cmd-admin-users"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-admin-users-list"
                         args: (("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                        ("create" own: #t json: #t own-about: "own-help-cmd-admin-users-create"
                         args: (("user" required: #t own-help: "own-help-admin-user")
                                ("email" long: "email" short: #\e required: #t own-help: "own-help-admin-email")
                                ("full_name" long: "full-name" short: #\n own-help: "own-help-admin-full_name")
                                ("password_stdin" long: "password-stdin" kind: flag own-help: "own-help-admin-password_stdin")
                                ("keep_password" long: "keep-password" kind: flag own-help: "own-help-admin-keep_password")
                                ("admin" long: "admin" kind: flag own-help: "own-help-admin-admin")
                                ("restricted" long: "restricted" kind: flag own-help: "own-help-admin-restricted")
                                ("notify" long: "notify" kind: flag own-help: "own-help-admin-notify")))
                        ("edit" own: #t json: #t own-about: "own-help-cmd-admin-users-edit"
                         args: (("user" required: #t own-help: "own-help-admin-user")
                                ("email" long: "email" short: #\e own-help: "own-help-admin-email")
                                ("full_name" long: "full-name" short: #\n own-help: "own-help-admin-full_name")
                                ("password_stdin" long: "password-stdin" kind: flag own-help: "own-help-admin-password_stdin")
                                ("new_password" long: "new-password" kind: flag conflicts: ("password_stdin") own-help: "own-help-admin-new_password")
                                ("admin" long: "admin" kind: flag own-help: "own-help-admin-admin")
                                ("no_admin" long: "no-admin" kind: flag conflicts: ("admin") own-help: "own-help-admin-no_admin")
                                ("lock" long: "lock" kind: flag own-help: "own-help-admin-lock")
                                ("unlock" long: "unlock" kind: flag conflicts: ("lock") own-help: "own-help-admin-unlock")
                                ("restricted" long: "restricted" kind: flag own-help: "own-help-admin-restricted")
                                ("unrestricted" long: "unrestricted" kind: flag conflicts: ("restricted") own-help: "own-help-admin-unrestricted")))
                        ("rename" own: #t own-about: "own-help-cmd-admin-users-rename"
                         args: (("user" required: #t own-help: "own-help-admin-user")
                                ("new_name" required: #t own-help: "own-help-admin-new_name")))
                        ("delete" own: #t own-about: "own-help-cmd-admin-users-delete"
                         args: (("user" required: #t own-help: "own-help-admin-user")
                                ("purge" long: "purge" kind: flag own-help: "own-help-admin-purge")
                                ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))))
                ("tokens" own: #t own-about: "own-help-cmd-admin-tokens"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-admin-tokens-list"
                         args: (("user" required: #t own-help: "own-help-admin-user")))
                        ("create" own: #t json: #t own-about: "own-help-cmd-admin-tokens-create"
                         args: (("user" required: #t own-help: "own-help-admin-user")
                                ("name" required: #t own-help: "own-help-admin-token_name")
                                ("scope" long: "scope" short: #\s required: #t kind: many own-help: "own-help-admin-scope")))
                        ("delete" own: #t own-about: "own-help-cmd-admin-tokens-delete"
                         args: (("user" required: #t own-help: "own-help-admin-user")
                                ("name" required: #t own-help: "own-help-admin-token_name")
                                ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))))
                ("orgs" own: #t json: #t own-about: "own-help-cmd-admin-orgs"
                 args: (("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                ("emails" own: #t json: #t own-about: "own-help-cmd-admin-emails"
                 args: (("query" own-help: "own-help-admin-email_query")
                        ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                ("runners" own: #t own-about: "own-help-cmd-admin-runners"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-admin-runners-list"
                         args: (("all" long: "all" short: #\a kind: flag own-help: "own-help-admin-runners-all")))
                        ("jobs" own: #t json: #t own-about: "own-help-cmd-actions-runners-jobs"
                         args: (("labels" long: "labels" short: #\l own-help: "own-help-actions-runners-labels")))
                        ("add" own: #t json: #t own-about: "own-help-cmd-admin-runners-add"
                         args: (("name" required: #t own-help: "own-help-admin-runner_name")
                                ("description" long: "description" short: #\d own-help: "own-help-admin-description")
                                ("ephemeral" long: "ephemeral" kind: flag own-help: "own-help-admin-ephemeral")))
                        ("delete" own: #t own-about: "own-help-cmd-admin-runners-delete"
                         args: (("id" required: #t type: usize own-help: "own-help-admin-id")))))
                ("hooks" own: #t own-about: "own-help-cmd-admin-hooks"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-repo-hooks-list")
                        ("add" own: #t json: #t own-about: "own-help-cmd-repo-hooks-add"
                         args: (("url" required: #t own-help: "own-help-repo-hooks-url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-repo-hooks-event")
                                ("type" long: "type" short: #\t type: (("forgejo") ("gitea") ("gogs") ("slack") ("discord") ("dingtalk") ("telegram") ("msteams") ("feishu") ("wechatwork") ("packagist")) default: "forgejo" own-help: "own-help-repo-hooks-type")
                                ("secret" long: "secret" short: #\s own-help: "own-help-repo-hooks-secret")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("form" long: "form" kind: flag own-help: "own-help-repo-hooks-form")
                                ("new_repos" long: "new-repos" kind: flag own-help: "own-help-admin-new_repos")))
                        ("edit" own: #t json: #t own-about: "own-help-cmd-repo-hooks-edit"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-hooks-id")
                                ("url" long: "url" short: #\u own-help: "own-help-more-hook_url")
                                ("event" long: "event" short: #\e kind: many own-help: "own-help-more-hook_events")
                                ("branch" long: "branch" short: #\b own-help: "own-help-repo-hooks-branch")
                                ("authorization" long: "authorization" own-help: "own-help-repo-hooks-authorization")
                                ("on" long: "on" kind: flag own-help: "own-help-more-on")
                                ("off" long: "off" kind: flag conflicts: ("on") own-help: "own-help-more-off")))
                        ("delete" own: #t own-about: "own-help-cmd-repo-hooks-delete"
                         args: (("id" required: #t type: usize own-help: "own-help-repo-hooks-id")))))
                ("quota" own: #t own-about: "own-help-cmd-admin-quota"
                 subs: (("show" own: #t json: #t own-about: "own-help-cmd-admin-quota-show"
                         args: (("user" required: #t own-help: "own-help-admin-quota-user")))
                        ("rules" own: #t own-about: "own-help-cmd-admin-quota-rules"
                         subs: (("list" own: #t json: #t own-about: "own-help-cmd-admin-quota-rules-list")
                                ("create" own: #t json: #t own-about: "own-help-cmd-admin-quota-rules-create"
                                 args: (("name" required: #t own-help: "own-help-admin-quota-rule")
                                        ("limit" long: "limit" short: #\l required: #t own-help: "own-help-admin-quota-limit")
                                        ("for" long: "for" short: #\f kind: many required: #t type: (("all") ("git:all") ("git:lfs") ("repos:all") ("repos:public") ("repos:private") ("assets:all") ("assets:attachments:all") ("assets:attachments:issues") ("assets:attachments:releases") ("assets:artifacts") ("assets:packages:all") ("assets:wiki")) own-help: "own-help-admin-quota-for")))
                                ("edit" own: #t json: #t own-about: "own-help-cmd-admin-quota-rules-edit"
                                 args: (("name" required: #t own-help: "own-help-admin-quota-rule")
                                        ("limit" long: "limit" short: #\l own-help: "own-help-admin-quota-limit")
                                        ("for" long: "for" short: #\f kind: many type: (("all") ("git:all") ("git:lfs") ("repos:all") ("repos:public") ("repos:private") ("assets:all") ("assets:attachments:all") ("assets:attachments:issues") ("assets:attachments:releases") ("assets:artifacts") ("assets:packages:all") ("assets:wiki")) own-help: "own-help-admin-quota-new_for")))
                                ("delete" own: #t own-about: "own-help-cmd-admin-quota-rules-delete"
                                 args: (("name" required: #t own-help: "own-help-admin-quota-rule")
                                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))))
                        ("groups" own: #t own-about: "own-help-cmd-admin-quota-groups"
                         subs: (("list" own: #t json: #t own-about: "own-help-cmd-admin-quota-groups-list")
                                ("create" own: #t json: #t own-about: "own-help-cmd-admin-quota-groups-create"
                                 args: (("name" required: #t own-help: "own-help-admin-quota-group")
                                        ("rule" long: "rule" short: #\r kind: many own-help: "own-help-admin-quota-with_rule")))
                                ("delete" own: #t own-about: "own-help-cmd-admin-quota-groups-delete"
                                 args: (("name" required: #t own-help: "own-help-admin-quota-group")
                                        ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))
                                ("add-rule" own: #t own-about: "own-help-cmd-admin-quota-groups-add-rule"
                                 args: (("group" required: #t own-help: "own-help-admin-quota-group")
                                        ("rule" required: #t own-help: "own-help-admin-quota-rule")))
                                ("remove-rule" own: #t own-about: "own-help-cmd-admin-quota-groups-remove-rule"
                                 args: (("group" required: #t own-help: "own-help-admin-quota-group")
                                        ("rule" required: #t own-help: "own-help-admin-quota-rule")))
                                ("users" own: #t json: #t own-about: "own-help-cmd-admin-quota-groups-users"
                                 args: (("group" required: #t own-help: "own-help-admin-quota-group")))
                                ("add-user" own: #t own-about: "own-help-cmd-admin-quota-groups-add-user"
                                 args: (("group" required: #t own-help: "own-help-admin-quota-group")
                                        ("user" required: #t own-help: "own-help-admin-quota-user")))
                                ("remove-user" own: #t own-about: "own-help-cmd-admin-quota-groups-remove-user"
                                 args: (("group" required: #t own-help: "own-help-admin-quota-group")
                                        ("user" required: #t own-help: "own-help-admin-quota-user")))))))
                ("cron" own: #t own-about: "own-help-cmd-admin-cron"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-admin-cron-list")
                        ("run" own: #t own-about: "own-help-cmd-admin-cron-run"
                         args: (("task" required: #t own-help: "own-help-admin-task")))))
                ("unadopted" own: #t own-about: "own-help-cmd-admin-unadopted"
                 subs: (("list" own: #t json: #t own-about: "own-help-cmd-admin-unadopted-list"
                         args: (("query" own-help: "own-help-admin-query")
                                ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                        ("adopt" own: #t own-about: "own-help-cmd-admin-unadopted-adopt"
                         args: (("name" required: #t own-help: "own-help-admin-name")))
                        ("delete" own: #t own-about: "own-help-cmd-admin-unadopted-delete"
                         args: (("name" required: #t own-help: "own-help-admin-name")
                                ("yes" long: "yes" short: #\y kind: flag own-help: "own-help-yes")))))))
        ("config" own: #t own-about: "own-help-cmd-config"
         subs: (("list" own: #t json: #t own-about: "own-help-cmd-config-list")
                ("get" own: #t own-about: "own-help-cmd-config-get"
                 args: (("name" required: #t own-help: "own-help-setup-name")))
                ("set" own: #t own-about: "own-help-cmd-config-set"
                 args: (("name" required: #t own-help: "own-help-setup-name")
                        ("value" required: #t own-help: "own-help-setup-value")
                        ("global" long: "global" short: #\g kind: flag own-help: "own-help-setup-global")))
                ("unset" own: #t own-about: "own-help-cmd-config-unset"
                 args: (("name" required: #t own-help: "own-help-setup-name")
                        ("global" long: "global" short: #\g kind: flag own-help: "own-help-setup-global")))))
        ("dashboard" own: #t json: #t own-about: "own-help-cmd-dashboard"
         args: (("owner" long: "owner" short: #\o own-help: "own-help-dashboard-owner")))
        ("notifications" own: #t own-about: "own-help-cmd-notifications"
         subs: (("list" json: #t own-about: "own-help-cmd-notifications-list"
                 args: (("repo" long: "repo" short: #\r type: repo own-help: "own-help-notifications-repo")
                        ("all" long: "all" short: #\a kind: flag own-help: "own-help-notifications-list-all")
                        ("type" long: "type" short: #\t type: (("issue") ("pull") ("commit") ("repository")) own-help: "own-help-notifications-list-type")
                        ("since" long: "since" type: date own-help: "own-help-more-since")
                        ("before" long: "before" type: date own-help: "own-help-more-before")
                        ("page" long: "page" short: #\p default: "1" type: page own-help: "own-help-page_number")))
                ("count" json: #t own-about: "own-help-cmd-notifications-count"
                 args: (("repo" long: "repo" short: #\r type: repo own-help: "own-help-notifications-repo")))
                ("view" json: #t own-about: "own-help-cmd-notifications-view"
                 args: (("id" required: #t type: usize own-help: "own-help-notifications-id")))
                ("browse" own-about: "own-help-cmd-notifications-browse"
                 args: (("id" type: usize own-help: "own-help-notifications-browse-id")))
                ("read" json: #t own-about: "own-help-cmd-notifications-read"
                 args: (("ids" kind: many type: usize own-help: "own-help-notifications-ids")
                        ("all" long: "all" short: #\a kind: flag conflicts: ("ids") own-help: "own-help-notifications-read-all")
                        ("repo" long: "repo" short: #\r type: repo conflicts: ("ids") own-help: "own-help-notifications-repo")))
                ("unread" json: #t own-about: "own-help-cmd-notifications-unread"
                 args: (("ids" required: #t kind: many type: usize own-help: "own-help-notifications-ids")))
                ("pin" json: #t own-about: "own-help-cmd-notifications-pin"
                 args: (("ids" required: #t kind: many type: usize own-help: "own-help-notifications-ids")))))
        ("api" own: #t own-about: "own-help-cmd-api"
         args: (("path" required: #t own-help: "own-help-api-path")
                ("method" long: "method" short: #\X own-help: "own-help-api-method")
                ("field" long: "field" short: #\f kind: many type: pair own-help: "own-help-api-field")
                ("json_field" long: "json-field" short: #\j kind: many type: pair own-help: "own-help-api-json_field")
                ("input" long: "input" type: path conflicts: ("field" "json_field" "all") own-help: "own-help-api-input")
                ("all" long: "all" short: #\a kind: flag own-help: "own-help-api-all")
                ("include" long: "include" short: #\i kind: flag conflicts: ("all") own-help: "own-help-api-include")
                ("repo" long: "repo" short: #\r type: repo own-help: "own-help-api-repo")
                ("remote" long: "remote" short: #\R own-help: "help-arg-remote")))
        ("version" json: #t own-about: "own-help-cmd-version"
         args: (("check" long: "check" kind: flag help: "help-arg-version-check")
                ("verbose" long: "verbose" short: #\v kind: flag own-help: "own-help-version-verbose")))
        ("completion" own-about: "own-help-cmd-completion"
         args: (("shell" required: #t type: (("bash") ("elvish") ("fish") ("power-shell") ("zsh") ("nushell")) own-help: "own-help-completion-shell")
                ("bin_name" long: "bin-name" own-help: "own-help-completion-bin_name")))))
