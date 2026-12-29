-dash =
    { IS_MINIMAL() ->
        [yes] -
       *[no] —
    }
-bullet =
    { IS_MINIMAL() ->
        [yes] -
       *[no] •
    }

help-arg-remote = The local git remote that points to the repo to operate on
help-arg-repo = The repo to operate on

msg-repo_not_found = Could not find the specified repo

msg-whoami = currently signed into {$name}@{$host}

help-cmd-auth-login = Log in to an instance
help-cmd-auth-login-long =
    Log in to an instance

    Opens an auth page in your browser
msg-auth-login-oauth_unsupported =
  Your installation of fj doesn't support `login` for {$host_domain}

  Please visit {$applications_url}
  to create a token, and use it to log in with `fj auth add-key`
msg-auth-login-canceled = Login canceled
msg-auth-login-browser_success = Authenticated! Close this tab and head back to your terminal.
msg-auth-login-browser_failure = Failed to authenticate.

help-cmd-auth-logout = Deletes login info for an instance
msg-auth_logout-success = signed out of {$host}
msg-auth_logout-already_signed_out = already not signed in to {$host}

help-cmd-auth-use_ssh = Enable or disable using SSH by default for certain instances
msg-auth-use_ssh-not_logged_in = not logged in to {$host}
msg-auth-use_ssh-enabled = now will use SSH for {$host} by default
msg-auth-use_ssh-disabled = will no longer use SSH for {$host} by default
msg-auth-use_ssh-already_enabled = already using SSH for {$host} by default
msg-auth-use_ssh-already_disabled = already not using SSH for {$host} by default

help-cmd-auth-add_token = Add an application token for an instance
help-cmd-auth-add_token-long =
    Add an application token for an instance

    Use this if `fj auth login` doesn't work.
help-arg-auth-add_token-token = The key to add. If not present, the key will be read in from stdin
msg-auth-add_token-prompt = new key:
msg-auth-add_token-already_exists = key for {$host} already exists

help-cmd-auth-list = List all instances you're currently logged into
msg-auth-list-none = No logins.

help-cmd-actions-tasks = List the tasks on a repo
help-arg-actions-tasks-page = The page to show. One page always includes up to 20 tasks

help-cmd-actions-variables = List and manage variables

help-cmd-actions-variables-list = List variables
help-arg-actions-variables-list-verbose = Also print owner_id and repo_id

help-cmd-actions-variables-create = Create a new variable
help-arg-actions-variables-create-name = The name of the new variable
help-arg-actions-variables-create-data = The data to save into the variable. Omit to invoke editor
help-arg-actions-variables-create-force = Override existing variables
msg-actions-variable-create-already_exists = variable already exists, pass --force to replace it.
msg-actions-variable-create-already_exists_forced = variable already exists, updating.

help-cmd-actions-variables-delete = Delete a variable
help-arg-actions-variables-delete-name = The variable to delete
msg-actions-variable-delete-success = Variable {$name} deleted.

help-cmd-actions-dispatch = Dispatch a workflow
help-arg-actions-dispatch-name = Name of the workflow to dispatch
help-arg-actions-dispatch-ref = Git revision to dispatch the workflow on
help-arg-actions-dispatch-inputs = Values to give as inputs to the run
msg-actions-dispatch-success = Dispatched workflow {$name} in {$ref} with {$n_inputs ->
        [one] 1 input
       *[other] {$n_inputs} inputs
    }.

help-cmd-actions-secrets = List and manage secrets

help-cmd-actions-secrets-list = List secrets

help-cmd-actions-secrets-create = Create a new actions secret
help-arg-actions-secrets-create-name = The name of the new secret
help-arg-actions-secrets-create-data = The data to save into the secret

help-cmd-actions-secrets-delete = Delete an actions secret
help-arg-actions-secrets-delete-name = The secret to delete

help-cmd-org-list = List all organizations
help-arg-org-list-page = Which page of the results to view
help-arg-org-list-only_member_of = Only list organizations you are a member of
msg-org-list-no_results = No results.
msg-org-list-page_number = Page {$page} of {$total}

help-cmd-org-view = View info about an organization
help-arg-org-view-name = The name of the organization to view
msg-org-view-org_name = { OPT($full_name) ->
       *[none] {STYLE("bold", "bright-cyan")}{$name}{STYLE("reset")}
        [some] {STYLE("bold", "bright-cyan")}{$full_name}{STYLE("reset")} {STYLE("light-gray")}({$name}){STYLE("reset")}
    }
msg-org-view-visibility = { $visibility ->
        [public] Public
        [limited] Limited
       *[private] Private
    }
msg-org-view-member_count = {$member_count ->
        [one] {STYLE("bold")} 1 {STYLE("reset")} member
       *[other] {STYLE("bold")}{$member_count}{STYLE("reset")} members
    }
msg-org-view-team_count = {$team_count ->
        [one] {STYLE("bold")} 1 {STYLE("reset")} team
       *[other] {STYLE("bold")}{$team_count}{STYLE("reset")} teams
    }

help-arg-org-options-full_name = The display name for the organization
help-arg-org-options-full_name-long =
    The display name for the organization

    This doesn't have the restrictions the `name` argument does, and can contain any UTF-8 text.
help-arg-org-options-description = The organization's description
help-arg-org-options-email = Contact email for the organization
help-arg-org-options-location = The organizations's location
help-arg-org-options-website = The organization's website
help-arg-org-options-visibility = The visibility of the organization
help-arg-org-options-visibility-long =
    The visibility of the organization

    Public organizations can be viewed by anyone, limited orgs can only be viewed by
    logged-in users, and private orgs can only be viewed by members of that org.
help-arg-org-options-admin_can_change_team_access = Whether the admin of a repo can change org teams' access to it

help-cmd-org-create = Create a new organization
help-arg-org-create-name = The username for the organization
help-arg-org-create-name-long =
    The username for the organization

    It can only have alphanumeric characters, dash, underscore, or period. It must start
    and end with an alphanumeric character, and can't have consecutive dashes, underscores,
    or periods.

    If you want a name that doesn't have these restrictions, see the `--full-name` option.
msg-org-create-invalid_character =
    Organization names can only have alphanumeric characters, dashes, underscores, or periods.
      If you want a name with other characters, try setting the --full-name flag
msg-org-create-invalid_starting_character =
    Organization names can only start with alphanumeric characters.
      If you want a name that starts with other characters, try setting the --full-name flag
msg-org-create-invalid_ending_character =
    Organization names can only end with alphanumeric characters.
      If you want a name that ends with other characters, try setting the --full-name flag
msg-org-create-invalid_consecutive_characters =
    Organization names can't have consecutive non-alphanumeric characters.
      If you want that in the name, try setting the --full-name flag
msg-org-create-success = created new {$visibility ->
        [public] public
        [limited] limited
       *[private] private
    } org { OPT($full_name) ->
       *[none] {STYLE("bold", "bright-cyan")}{$name}{STYLE("reset")}
        [some] {STYLE("bold", "bright-cyan")}{$full_name}{STYLE("reset")} {STYLE("light-gray")}({$name}){STYLE("reset")}
    }

help-cmd-org-edit = Edit an organization's information
help-arg-org-edit-name = The name of the organization to edit
help-arg-org-edit-name-long =
    The name of the organization to edit

    Note that this is the username, *not* the display name.

help-cmd-org-activity = View the activity in an organization
help-arg-org-activity-name = The name of the organization to view activity for

help-cmd-org-members = List the members of an organization
help-arg-org-members-org = The name of the organization to view the members of
help-arg-org-members-page = Which page of the results to view
msg-org-members-no_results = No results.
msg-org-members-page_number = Page {$page} of {$total}
msg-org-members-entry = { OPT($full_name) ->
       *[none] {STYLE("bold", "bright-cyan")}{$username}{STYLE("reset")}
        [some] {STYLE("bold", "bright-cyan")}{$full_name}{STYLE("reset")} {STYLE("light-gray")}({$username}){STYLE("reset")}
    }

help-cmd-org-visibility = View and change the visibility of your membership in an organization
help-arg-org-visibility-org = The name of the organization to view your visibility in
help-arg-org-visibility-set = Set a new visibility for yourself
msg-org-visibility-public = You are a public member of {STYLE("bold", "bright-cyan")}{$org_name}{STYLE("reset")}
msg-org-visibility-private = You are a private member of {STYLE("bold", "bright-cyan")}{$org_name}{STYLE("reset")}
msg-org-visibility-set_public = You are now a public member of {STYLE("bold", "bright-cyan")}{$org_name}{STYLE("reset")}
msg-org-visibility-set_private = You are now a private member of {STYLE("bold", "bright-cyan")}{$org_name}{STYLE("reset")}
msg-org-visibility-not_member = You are not a member of {STYLE("bold", "bright-cyan")}{$org_name}{STYLE("reset")}

help-cmd-org-label-list = List all the issue labels an organization uses
help-arg-org-label-list-org = The name of the organization to list the labels of

help-cmd-org-label-add = Add a new issue label to an organization
help-arg-org-label-add-org = The name of the organization the label should be added to
help-arg-org-label-add-name = The name of the label to add
help-arg-org-label-add-color = The hexcode of the label to add
help-arg-org-label-add-description = A description of what the label is for
help-arg-org-label-add-exclusive = If this label is named {"`{scope}/{name}`"}, make it exclusive with other labels with the same scope
msg-org-label-add-success = Created new label {$label}

help-cmd-org-label-edit = Edit an issue label an organization uses
help-arg-org-label-edit-org = The name of the organization the label is in
help-arg-org-label-edit-name = The name of the label to edit
help-arg-org-label-edit-new_name = Set a new name for the label
help-arg-org-label-edit-color = Set a new hexcode for the label
help-arg-org-label-edit-description = Set a description of what the label is for
help-arg-org-label-edit-exclusive = Set whether this label is exclusive with others of the same scope
help-arg-org-label-edit-archived = Set whether this label is archived
msg-org-label-edit-success = Changed label {$old_label} to {$label}

help-cmd-org-label-rm = Remove an issue label from an organization
help-arg-org-label-rm-org = The name of the organization the label is in
help-arg-org-label-rm-label = The name of the label to remove from the organization
msg-org-label-remove-success = Removed label {$label}

help-cmd-org-repo-list = List all the repos owned by this organization
help-arg-org-repo-list-org = The name of the organization to list the repos of
help-arg-org-repo-list-page = Which page of the results to view
msg-org-repo-list-no_results = No results.
msg-org-repo-list-page_number = Page {$page} of {$total}

help-cmd-org-repo-create = Create a new repository in this organization
help-arg-org-repo-create-org = The name of the organization to create the repo in

help-cmd-org-team-list = View all the teams in an organization
help-arg-org-team-list-org = The name of the organization to list the teams in

help-cmd-org-team-view = View info about a single team
help-arg-org-team-view-org = The name of the organization the team is part of
help-arg-org-team-view-name = The name of the team to view
msg-org-team-view = {STYLE("bright-blue", "bold")}{$name}{STYLE("reset")} in org {STYLE("bold")}{$org}{STYLE("reset")} {$admin ->
        [yes] {-dash} {STYLE("bright-red")}Admin{STYLE("reset")}
       *[no] {""}
    }
msg-org-team-view-read_only = Read Only:
msg-org-team-view-read_write = Read/Write:
msg-org-team-view-perms-wiki = Wikis
msg-org-team-view-perms-ext_wiki = External Wikis
msg-org-team-view-perms-issues = Issues
msg-org-team-view-perms-ext_issues = External Issues
msg-org-team-view-perms-pulls = Pull Requests
msg-org-team-view-perms-projects = Projects
msg-org-team-view-perms-actions = CI
msg-org-team-view-perms-code = Code
msg-org-team-view-perms-releases = Releases
msg-org-team-view-perms-packages = Packages

help-arg-org-team-options-description = A description of what the team does
help-arg-org-team-options-read_permissions = A comma-separated list of read permissions to give this team
help-arg-org-team-options-read_permissions-long =
    A comma-separated list of read permissions to give this team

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
help-arg-org-team-options-write_permissions = A comma-separated list of read+write permissions to give this team
help-arg-org-team-options-write_permissions-long =
    A comma-separated list of read+write permissions to give this team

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

help-cmd-org-team-create = Create a new team
help-arg-org-team-create-org = The name of the organization to create the team in
help-arg-org-team-create-name = The name of the new team
help-arg-org-team-create-name-long =
    The name of the new team

    This must only contain alphanumeric characters
help-arg-org-team-create-can_create_repos = Allow members of this team to create repos in the organization
help-arg-org-team-create-include_all_repos = Give this team access to every repo
help-arg-org-team-create-admin = Give this team administrator abilities in the organization
msg-org-team-create-success = created new {$admin ->
        [yes] admin
       *[no] {""}
    } team {STYLE("bright-blue", "bold")}{$name}{STYLE("reset")} in org {STYLE("bold")}{$org}{STYLE("reset")}

help-cmd-org-team-edit = Edit a team's information and permissions
help-arg-org-team-edit-org = The name of the organization the team is in
help-arg-org-team-edit-name = The name of the team to edit
help-arg-org-team-edit-can_create_repos = Allow members of this team to create repos in the organization
help-arg-org-team-edit-include_all_repos = Give this team access to every repo
help-arg-org-team-edit-admin = Give this team administrator abilities in the organization

help-cmd-org-team-delete = Delete a team from an organization
help-cmd-org-team-delete-long =
    Delete a team from an organization

    Note that this does NOT delete the repos the team has!
help-arg-org-team-delete-org = The name of the organization the team is in
help-arg-org-team-delete-name = The name of the team to delete
msg-org-team-delete-confirmation = Are you sure you want to delete {STYLE("bold")}{$org}/{$name}{STYLE("reset")}?
    .yes =
        Yes
        yes
        Y
        y
    .no =
        No
        no
        N
        n

help-cmd-org-team-repo-list = List all the repos this team can access
help-arg-org-team-repo-list-org = The name of the organization the team is in
help-arg-org-team-repo-list-team = The name of the team to view the repos of
help-arg-org-team-repo-list-page = Which page of the results to view
msg-org-team-repo-list-no_results = No results.
msg-org-team-repo-list-page_number = Page {$page} of {$total}

help-cmd-org-team-repo-add = Add access to an existing repo to a team
help-arg-org-team-repo-add-org = The name of the organization the team is in
help-arg-org-team-repo-add-team = The name of the team to add a repo to
help-arg-org-team-repo-add-repo = The name of the repo to add to the team
msg-org-team-repo-add-success =
    Added {STYLE("bold")}{$org}/{$repo}{STYLE("reset")} to team {STYLE("bold", "bright-blue")}{$team}{STYLE("reset")}

help-cmd-org-team-repo-rm = Remove access to a repo from a team
help-cmd-org-team-repo-rm-long =
    Remove access to a repo from a team

    Note that this does NOT delete the repository!
help-arg-org-team-repo-rm-org = The name of the organization the team is in
help-arg-org-team-repo-rm-team = The name of the team to remove the repo from
help-arg-org-team-repo-rm-repo = The name of the repo to remove from the team
msg-org-team-repo-rm-success =
    Removed {STYLE("bold")}{$org}/{$repo}{STYLE("reset")} from team {STYLE("bold", "bright-blue")}{$team}{STYLE("reset")}

help-cmd-org-team-member-list = List all the members of a team
help-arg-org-team-member-list-org = The name of the organization the team is in
help-arg-org-team-member-list-team = The name of the team to view the members of
help-arg-org-team-member-list-page = Which page of the results to view
msg-org-team-member-list-no_results = No results.
msg-org-team-member-list-page_number = Page {$page} of {$total}

help-cmd-org-team-member-add = Add someone to a team
help-arg-org-team-member-add-org = The name of the organization the team is in
help-arg-org-team-member-add-team = The name of the team to add a user to
help-arg-org-team-member-add-user = The name of the user to add to the team
msg-org-team-member-add-success =
    Added {STYLE("bold", "bright-cyan")}{$user}{STYLE("reset")} to team {STYLE("bold", "bright-blue")}{$team}{STYLE("reset")}

help-cmd-org-team-member-rm = Remove someone from a team
help-arg-org-team-member-rm-org = The name of the organization the team is in
help-arg-org-team-member-rm-team = The name of the team to remove the user from
help-arg-org-team-member-rm-user = The name of the user to remove from the team
msg-org-team-member-rm-success =
    Removed {STYLE("bold", "bright-cyan")}{$user}{STYLE("reset")} from team {STYLE("bold", "bright-blue")}{$team}{STYLE("reset")}

help-cmd-issue-create = Create a new issue on a repo
help-arg-issue-create-title = Title of the issue
help-arg-issue-create-body = The text body of the issue
help-arg-issue-create-body-long =
    The text body of the issue

    Leaving this out will open your editor, unless --body-file is specified.
help-arg-issue-create-body_file = The file to read the text body of the issue from
help-arg-issue-create-template = The template to use when creating an issue
help-arg-issue-create-template-long =
    The template to use when creating an issue

    If the repo has disabled blank issues, this flag is required.
help-arg-issue-create-no_template = Don't use a template for this issue
help-arg-issue-create-no_template-long =
    Don't use a template for this issue

    If the repo has disabled blank issues, this will fail.
help-arg-issue-create-milestone = Add this issue to the given milestone
help-arg-issue-create-repo = The repo to create this issue on
help-arg-issue-create-web = Open the issue creation page in your web browser
msg-issue-create-no_templates = {$owner}/{$repo} does not have any issue templates
msg-issue-create-templates_required =
    {$owner}/{$repo} requires using a template.
    Please choose one with `--template <NAME>`.
msg-issue-create-templates_enabled =
    {$owner}/{$repo} uses issue templates.
    Please choose one with `--template <NAME>`,
    or use `--no-template` to write one from scratch".
msg-issue-create-success = created issue #{$number}: {$title}

help-cmd-issue-view = View an issue's info
help-arg-issue-view-issue = The issue to view
help-cmd-issue-view-body = View an issue's title and body. The default
msg-issue-view-header =
    {STYLE("yellow")}{$title} {STYLE("dark-grey")}#{$number}{STYLE("reset")}"
    By {STYLE("white")}{$author}{STYLE("reset")} {-dash} {$state ->
        [open] {STYLE("bright-green")}Open{STYLE("reset")}
        [closed] {STYLE("bright-red")}Closed{STYLE("reset")}
       *[other] $state
    }
msg-issue-view-comment_count = { $comments ->
        [one] 1 comments
       *[other] {$comments} comments
    }

help-cmd-issue-view-comment = View a specific comment

help-cmd-issue-view-comments = List every comment

help-cmd-issue-view-assignees = List the users assigned to this issue
msg-view-assignees-header = Assigned to ({ $count ->
        [one] 1 user
       *[other] {$count} users
    }):
msg-view-assignees-entry = { OPT($full_name) ->
       *[none] {-bullet} {$login}
        [some] {-bullet} {$full_name} {STYLE("dark-grey")}({$login}){STYLE("reset")}
    }
msg-view-assignees-empty = No one is assigned.

help-cmd-issue-search = Search for an issue in a repo
help-arg-issue-search-repo = The repo to search in
help-arg-issue-search-state = Filter issues by state. Default: open
help-arg-issue-search-all = Display all issues
msg-issue-search-page-total = { $total_pages ->
        [one] {$issues ->
            [one] 1 issue
           *[other] {$issues} issues
        }
       *[other] Page {$page} out of {$total_pages} pages in total ({$issues ->
            [one] 1 issue
           *[other] {$issues} issues
       })
    }
help-arg-issue-search-milestones = Comma-separated list of milestones to filter by
msg-issue-search-entry = #{$number}: {$title} (by {$author})

help-cmd-issue-templates = List the issue templates in a repo
help-arg-issue-templates-repo = The repo to view the templates of
msg-issue-templates-none = No issue templates or contact info.
msg-issue-templates-blank_allowed = '--no-template' is allowed
msg-issue-templates-blank_not_allowed = '--no-template' is not allowed

msg-issue-view-comments-comment_header = { OPT($full_name) ->
       *[none] {STYLE("bold", "bright-cyan")}{$username}{STYLE("reset")} said:
        [some] {STYLE("bold", "bright-cyan")}{$full_name}{STYLE("reset")} {STYLE("dark-gray")}({$username}){STYLE("reset")} said:
    }
msg-issue-view-comments-attachments = { $attachments ->
        [one] 1 attachment
       *[other] {$attachments} attachments
    }

help-cmd-issue-edit = Edit an issue

help-cmd-issue-edit-title = Edit an issue's title
msg-issue-edit-title-empty = title cannot be empty
msg-issue-edit-title-no_newlines = title cannot contain newlines

help-cmd-issue-edit-body = Edit an issue's text content

help-cmd-issue-edit-comment = Edit a comment on an issue

help-cmd-issue-edit-labels = Edit an issue's labels
help-arg-issue-edit-labels-add = The labels to add
help-arg-issue-edit-labels-rm = The labels to remove

help-cmd-issue-edit-milestone = Edit an issue's milestone

help-cmd-issue-comment = Add a comment on an issue
help-arg-issue-comment-issue = The issue to comment on
help-arg-issue-comment-body = The text content of the comment
help-arg-issue-comment-body-long =
    The text content of the comment

    Leaving this out will open your editor, unless --body-file is specified.
help-arg-issue-comment-body_file = The file to read the text content of the comment from

help-cmd-issue-assign = Assign users to an issue
help-arg-issue-assign-issue = The issue to assign users to
help-arg-issue-assign-users = The usernames of the users to assign to this issue
msg-issue-assign-success =
    assigned {$added ->
        [one] 1 user
       *[other] {$added} users
    } to {$owner}/{$repo}#{$number} {$duplicate ->
        [0] {""}
        [one] {$added ->
            [0] (user was already assigned)
           *[other] (1 user was already assigned)
        }
       *[other] {$added ->
            [0] (all users were already assigned)
           *[other] ({$duplicate} users were already assigned)
        }
    }

help-cmd-issue-unassign = Unassign users from an issue
help-arg-issue-unassign-issue = The issue to unassign users from
help-arg-issue-unassign-users = The usernames of the users to unassign from this issue
msg-issue-unassign-success =
    unassigned {$removed ->
        [one] 1 user
       *[other] {$removed} users
    } from {$owner}/{$repo}#{$number} {$duplicate ->
        [0] {""}
        [one] {$removed ->
            [0] (user was already not assigned)
           *[other] (1 user was already not assigned)
        }
       *[other] {$removed ->
            [0] (all users were already not assigned)
           *[other] ({$duplicate} users were already not assigned)
        }
    }

help-cmd-issue-close = Close an issue
help-arg-issue-close-issue = The issue to close
help-arg-issue-close-with_msg = A comment to leave on the issue before closing it
msg-issue-close-success = Closed issue #{$number}: "{$title}"

help-cmd-issue-browse = Open an issue in your browser

help-cmd-issue-depend = Manage issues this issue depends on
help-cmd-issue-block = Manage issues this issue blocks

# Shared between `issue` and `pr` depend/block subcommands
help-cmd-depend-add = Add one or more dependencies
help-cmd-depend-remove = Remove one or more dependencies
help-cmd-depend-list = List dependencies

help-cmd-block-add = Add one or more blocking relationships
help-cmd-block-remove = Remove one or more blocking relationships
help-cmd-block-list = List blockers

help-arg-depend-add-target = One or more issues to add as dependencies
help-arg-depend-remove-target = One or more issues to remove from dependencies
help-arg-block-remove-target = One or more issues to unblock

help-arg-issue-depend-add-issue = The issue to operate on
help-arg-issue-depend-remove-issue = The issue to operate on
help-arg-issue-depend-list-issue = The issue whose dependencies to list

help-arg-issue-block-add-issue = The issue to operate on
help-arg-issue-block-add-target = One or more issues this issue should block
help-arg-issue-block-remove-issue = The issue to operate on
help-arg-issue-block-list-issue = The issue whose blockers to list

msg-issue-depend-add-success =
    { $count ->
        [one] Added 1 dependency to #{$issue}
       *[other] Added {$count} dependencies to #{$issue}
    }
msg-issue-depend-remove-success =
    { $count ->
        [one] Removed 1 dependency from #{$issue}
       *[other] Removed {$count} dependencies from #{$issue}
    }
msg-issue-block-add-success =
    { $count ->
        [one] Added 1 blocking relationship from #{$issue}
       *[other] Added {$count} blocking relationships from #{$issue}
    }
msg-issue-block-remove-success =
    { $count ->
        [one] Removed 1 blocking relationship from #{$issue}
       *[other] Removed {$count} blocking relationships from #{$issue}
    }
msg-issue-dep-target-required = at least one target issue is required
msg-issue-depend-no_repo_info = can't figure what repo to access, try specifying it via `{ "{" }owner{ "}" }/{ "{" }repo{ "}" }#{ "{" }number{ "}" }` on the issue or target arguments
msg-pr-depend-no_repo_info = can't figure what repo to access, try specifying with `--repo`
msg-issue-depend-list-empty = No dependencies.
msg-issue-block-list-empty = No blockers.
msg-issue-depend-list-header = {STYLE("bold")}Dependencies of{STYLE("reset")} {$owner}/{$repo} {-dash} #{$number}
msg-issue-block-list-header = {STYLE("bold")}Issues blocked by{STYLE("reset")} {$owner}/{$repo} {-dash} #{$number}
msg-issue-dep-list-entry = {"  "}#{$number} {STYLE("bold")}{$title}{STYLE("reset")} ({$state ->
        [closed] closed
        [merged] merged
        [draft] draft
       *[open] open
    })

msg-pr-couldnt_guess = could not guess pull request number, please specify
msg-pr-not_found = could not find PR


help-cmd-pr-view = View the contents of a pull request
help-arg-pr-view-id = The pull request to view

help-cmd-pr-view-body = View the title and body of a pull request
msg-pr-view-header =
    {STYLE("yellow")}{$title} {STYLE("dark-grey")}#{$number}{STYLE("reset")}
    By {STYLE("white")}{$username}{STYLE("reset")} {-dash} {$state ->
        [draft] {STYLE("light-grey")}Draft{STYLE("reset")}
        [open] {STYLE("bright-green")}Open{STYLE("reset")}
        [merged] {STYLE("bright-magenta")}Merged{STYLE("reset")}
        [closed] {STYLE("bright-red")}Closed{STYLE("reset")}
       *[other] $state
    } {-dash} {STYLE("bright-green")}+{$additions} {STYLE("bright-red")}-{$deletions}{STYLE("reset")}
    {OPT($head_branch) ->
       *[none] Into `{$base_branch}`
        [some] From `{$head_branch}` into `{$base_branch}`
    }
msg-pr-view-comment_count = { $comments ->
        [one] 1 comments
       *[other] {$comments} comments
    }

help-cmd-pr-view-comment = View a comment on a pull request
help-arg-pr-view-comment-idx = The index of the comment to view, 0-indexed

help-cmd-pr-view-comments = View all comments on a pull request

help-cmd-pr-view-labels = View the labels applied to a pull request

help-cmd-pr-view-assignees = List the users assigned to this pull request

help-cmd-pr-view-diff = View the diff between the base and head branches of a pull request
help-arg-pr-view-diff-patch = Get the diff in patch format
help-arg-pr-view-diff-editor = View the diff in your text editor
msg-pr-view-diff-volatile = changes made to the diff will not persist

help-cmd-pr-view-files = View the files changed in a pull request

help-cmd-pr-view-commits = View the commits in a pull request
help-arg-pr-view-commits-oneline = View one commit per line

help-cmd-pr-status = View the mergability and CI status of a pull request
help-arg-pr-status-id = The pull request to view
help-arg-pr-status-wait = Wait for all checks to finish before exiting
msg-pr-status-merged = {STYLE("bright-magenta")}Merged{STYLE("reset")} by {$merged_by} on {DATETIME($merged_at, dateStyle: "long", timeStyle: "long")}
msg-pr-status-header = {$state ->
        [draft] {STYLE("light-grey")}Draft{STYLE("reset")} {-dash} Can't merge draft PR
        [open] {STYLE("bright-green")}Open{STYLE("reset")} {-dash} {$mergeable ->
           *[yes] Can be merged
            [no] {STYLE("bright-red")}Merge conflicts{STYLE("reset")}
        }
        [closed] {STYLE("bright-red")}Closed{STYLE("reset")} {-dash} Reopen to merge
       *[other] Unknown
    }
msg-pr-status-entry = {$state ->
        [success] {STYLE("bright-green")}Success{STYLE("reset")}
        [pending] {STYLE("yellow")}Pending{STYLE("reset")}
        [warning] {STYLE("bright-yellow")}Warning{STYLE("reset")}
        [failure] {STYLE("bright-red")}Failure{STYLE("reset")}
        [skipped] {STYLE("grey")}Skipped{STYLE("RESET")}
        [error] {STYLE("bright-red")}Error{STYLE("reset")}
       *[other] Unknown
    } {-dash} {$context}

help-cmd-pr-review = Manage reviews on a pull request
help-arg-pr-review-id = The pull request to act on

help-cmd-pr-review-list = List reviews on a pull request
help-arg-pr-review-list-comments = List inline comments in reviews on a pull request
help-arg-pr-review-list-all = Include all reviews, including stale and dismissed ones
msg-pr-review-list-none = No reviews.
msg-pr-review-list-only_stale = Only stale or dismissed reviews, use --all to display them.
msg-pr-review-list-review_header = {$review_type ->
        [approved] {STYLE("bright-green")}Approved{STYLE("reset")}
        [changes-requested] {STYLE("bright-yellow")}Changes requested{STYLE("reset")}
        [comment] {STYLE("bright-yellow")}Comment{STYLE("reset")}
        [pending] {STYLE("light-grey")}Pending Review{STYLE("reset")}
       *[other] Unknown
    } by {STYLE("bold")}{$reviewer}{STYLE("reset")}
    {STYLE("dark-grey")}{$comments ->
        [one] 1 comment
       *[other] {$comments} comments
    }, made on {DATETIME($timestamp, dateStyle: "long", timeStyle: "short")}{STYLE("reset")} {$state ->
        [stale] {STYLE("bold")}(stale){STYLE("reset")}
        [dismissed] {STYLE("bold")}(dismissed){STYLE("reset")}
       *[other] {""}
    }
msg-pr-review-list-comment_position = In {STYLE("bold")}{$path}:{$position}{STYLE("reset")}:
msg-pr-review-list-comment_header = {STYLE("bold", "bright-cyan")}{$commenter}{STYLE("reset")} commented {OPT($resolver) ->
       *[none] {""}
        [some] (resolved by {$resolver})
    }:

help-cmd-pr-review-request = Request reviewer on a pull request
help-arg-pr-review-request-reviewers = The usernames of the users to request a review from
help-arg-pr-review-request-team = The team names to request a review from
msg-pr-review-request-success = Requested reviews on #{$number}

help-cmd-pr-create = Create a new pull request
help-arg-pr-create-base = The branch to merge onto
help-arg-pr-create-head = The branch to pull changes from
help-arg-pr-create-title = What to name the new pull request
help-arg-pr-create-title-long =
    What to name the new pull request

    Prefix with "WIP: " to mark this PR as a draft.
help-arg-pr-create-body = The text body of the pull request
help-arg-pr-create-body-long =
    The text body of the pull request

    Leaving this out will open your editor, unless --body-file is specified.
help-arg-pr-create-body_file = The text body of the issue, to read from a file
help-arg-pr-create-autofill = Automatically populate the PR's title and body from its commits
help-arg-pr-create-autofill-long =
    Automatically populate the PR's title and body from its commits

    If there's a single commit, the PR will match its title and contents.
    Otherwise the title will be the branch title, and the contents will
    include a list of every commit's message.
help-arg-pr-create-repo = The repo to create this pull request on
help-arg-pr-create-web = Open the PR creation page in your web browser
help-arg-pr-create-agit = Open the PR using AGit workflow
help-arg-pr-create-milestone = Add this PR to the given milestone
msg-pr-create-cross_instance = cannot create pull request across instances; base is on {$base_instance}, while head is tracking {$head_instance}
msg-pr-create-success = created pull request #{$number}: {$title}
msg-pr-create-agit_success = created pull request: {$title}
msg-pr-create-agit_push_cfg_question =
    Would you like to set the needed git config
    items so that `git push` works for this pr?
msg-pr-create-agit_push_cfg_prompt = (y/N/?)
    .yes =
        Yes
        yes
        Y
        y
    .no =
        No
        no
        N
        n
    .help =
        Help
        help
        H
        h
        ?
msg-pr-create-agit_force_push_warning =
    {STYLE("bold")}Note:{STYLE("reset")}
      `git push --force[-with-lease]` is not supported for AGit PRs.
      You can use `git push -o force=true` instead.
msg-pr-create-agit_push_cfg_help = This would set the following config options:

help-cmd-pr-merge = Merge a pull request
help-arg-pr-merge-pr = The pull request to merge
help-arg-pr-merge-method = The merge style to use
help-arg-pr-merge-delete = Option to delete the corresponding branch afterwards
help-arg-pr-merge-title = The title of the merge or squash commit to be created
help-arg-pr-merge-message = The body of the merge or squash commit to be created
msg-pr-merge-commit_title_unsupported-rebase = rebase does not support commit title
msg-pr-merge-commit_title_unsupported-ff = ff-only does not support commit title
msg-pr-merge-commit_title_unsupported-manual = manually merged does not support commit title
msg-pr-merge-default_message = Reviewed-on: {$pr_url}
msg-pr-merge-success = Merged PR #{$number} \"{$title}\" into `{$base_branch}`

help-cmd-pr-checkout = Checkout a pull request in a new branch
help-arg-pr-checkout-pr = The pull request to check out
help-arg-pr-checkout-pr-long =
    The pull request to check out

    Prefix with ^ to get a pull request from the parent repo.
help-arg-pr-checkout-branch_name = The name to give the newly created branch
help-arg-pr-checkout-branch_name-long =
    The name to give the newly created branch

    Defaults to naming after the host url, repo owner, and PR number.
help-arg-pr-checkout-ssh = Pull the commits using SSH instead of HTTP(S)
help-arg-pr-checkout-identity_file = An SSH key file to use when cloning over SSH
msg-pr-checkout-dirty = Cannot checkout PR; working directory has uncommitted changes
msg-pr-checkout-not_fork = cannot get parent repo, {$repo} is not a fork
msg-pr-checkout-success = Checked out PR #{$number}: {$title}
    {$new_branch ->
       *[yes] On new branch {$branch_name}
        [no] Updated branch to latest commit
    }

help-cmd-pr-comment = Add a comment on a pull request
help-arg-pr-comment-pr = The pull request to comment on
help-arg-pr-comment-body = The text content of the comment
help-arg-pr-comment-body-long =
    The text content of the comment

    Leaving this out will open your editor, unless --body-file is specified.
help-arg-pr-comment-body_file = The file to read the text content of the comment from

help-cmd-pr-assign = Assign users to a pull request
help-arg-pr-assign-users = The usernames of the users to assign to this PR

help-cmd-pr-unassign = Unassign users from a pull request
help-arg-pr-unassign-users = The usernames of the users to unassign from this PR

help-cmd-pr-depend = Manage issues this pull request depends on
help-cmd-pr-block = Manage issues this pull request blocks

help-arg-pr-depend-add-pr = The pull request to operate on
help-arg-pr-depend-remove-pr = The pull request to operate on
help-arg-pr-depend-list-pr = The pull request whose dependencies to list

help-arg-pr-block-add-pr = The pull request to operate on
help-arg-pr-block-add-target = One or more issues this pull request should block
help-arg-pr-block-remove-pr = The pull request to operate on
help-arg-pr-block-list-pr = The pull request whose blockers to list

help-cmd-pr-edit = Edit the contents of a pull request
help-arg-pr-edit-pr = The pull request to edit

help-cmd-pr-edit-title = Edit the title
help-arg-pr-edit-title-new_title = New PR title
help-arg-pr-edit-title-new_title-long =
    New PR title

    Leaving this out will open the current title in your editor.

help-cmd-pr-edit-body = Edit the text body
help-arg-pr-edit-body-new_body = New PR body
help-arg-pr-edit-body-new_body-long =
    New PR body

    Leaving this out will open the current body in your editor.

help-cmd-pr-edit-comment = Edit a comment
help-arg-pr-edit-comment-idx = The index of the comment to edit, 0-indexed
help-arg-pr-edit-comment-new_body = New comment body
help-arg-pr-edit-comment-new_body-long =
    New comment body

    Leaving this out will open the current body in your editor.

help-cmd-pr-edit-labels = Edit the applied labels
help-arg-pr-edit-labels-add = The labels to add
help-arg-pr-edit-labels-rm = The labels to remove

help-cmd-pr-edit-milestone = Edit a PR's milestone

help-cmd-pr-close = Close a pull request, without merging
help-arg-pr-close-pr = The pull request to close
help-arg-pr-close-with_msg = A comment to add before closing
help-arg-pr-close-with_msg-long =
    A comment to add before closing

    Adding without an argument will open your editor

help-cmd-pr-browse = Open a pull request in your browser
help-arg-pr-browse-id = The pull request to open in your browser

help-cmd-pr-search = Search a repository's pull requests
help-arg-pr-search-state = Filter PRs by state. Default: open
help-arg-pr-search-repo = The repo to search in
help-arg-pr-search-all = Display all pull requests
help-arg-pr-search-milestones = Comma-separated list of milestones to filter by
msg-pr-search-page-argument-error = expected a positive integer
msg-pr-search-page-total = { $total_pages ->
        [one] {$pull_requests ->
            [one] 1 pull request
           *[other] {$pull_requests} pull requests
        }
       *[other] Page {$page} out of {$total_pages} pages in total ({$pull_requests ->
            [one] 1 pull request
           *[other] {$pull_requests} pull requests
       })
    }
msg-pr-search-entry = #{$number}: {$title} (by {$author})

msg-repo-no_host_given = cannot find repo, no host specified
msg-repo-no_info_given =
    no repo info specified

    If you're trying to operate on a repository in the current directory, try adding a remote
    referencing the forgejo instance. If you have multiple remotes, try setting one as upstream to the
    current branch. You may also specify a host explicitly using the `--host` argument.

msg-repo-fallback_host-invalid_url = warn: `FJ_FALLBACK_HOST` is not set to a valid url

msg-repo-arg_no_owner = repo name should be in the format [HOST/]OWNER/NAME

msg-repo-name_needed = couldn't get repo name, please specify

help-cmd-repo-create = Create a new repository
help-arg-repo-create-remote = Creates a new remote with the given name for the new repo
help-arg-repo-create-push = Pushes the current branch to the default branch on the new repo
help-arg-repo-create-push-long =
    Pushes the current branch to the default branch on the new repo

    Implies `--remote=origin` (setting remote manually overrides this)
help-arg-repo-create-ssh = Use SSH for the new remote instead of HTTP(S)
help-arg-repo-create-format = Specify the repository's object format. Default: sha1
msg-repo-create-remote_exists = A remote named \"{$remote_name}\" already exists
msg-repo-create-success = created new repo at {$url}
msg-repo-create-detached_head = HEAD is not on a branch; cannot push to remote
msg-repo-create-branch_invalid_utf8 = branch name invalid utf-8

help-cmd-repo-fork = Fork a repository onto your account
msg-repo-fork-conflicting_hosts = conflicting hosts {$host_a} and {$host_b}. please only specify one
msg-repo-fork-success = Forked {$parent_owner}/{$parent_name} into {$fork_name}

help-cmd-repo-migrate = Migrate or mirror an existing repository
help-arg-repo-migrate-repo = URL of the repo to migrate
help-arg-repo-migrate-name = Name of the new mirror, and optionally which org/user should own it
help-arg-repo-migrate-mirror = Whether to mirror the repo instead of migrating it
help-arg-repo-migrate-private = Whether the new migration should be private
help-arg-repo-migrate-include = Comma-separated list of items to include. Defaults to nothing but git data
help-arg-repo-migrate-include-long =
    Comma-separated list of items to include. Defaults to nothing but git data

    These are `lfs`, `wiki`, `issues`, `prs`, `milestones`, `labels`, and `releases`.
    You can use `all` to include everything.

help-arg-repo-migrate-lfs_endpoint = The URL to fetch LFS files from
help-arg-repo-migrate-service = The type of Git service the original repo is on. Defaults to `git`
help-arg-repo-migrate-token = If enabled, will read an access token in from stdin to use for fetching
help-arg-repo-migrate-token-long =
    If enabled, will read an access token in from stdin to use for fetching

    Mutually exclusive with `--login`
help-arg-repo-migrate-login = If enabled, will read a username and password from stdin to use for fetching
help-arg-repo-migrate-login-long =
    If enabled, will read a username and password from stdin to use for fetching

    Mutually exclusive with `--token`.

    This is not recommended, `--token` should be used instead whenever possible.
msg-repo-migrate-git_only = Migrating from a `git` service doesn't support migration items other than LFS. Please specify a different service or remove the included items
msg-repo-migrate-username_prompt = Username:
msg-repo-migrate-password_prompt = Password:
msg-repo-migrate-token_prompt = Token:
msg-repo-migrate-migrating = Migrating...
msg-repo-migrate-success = Done! View online at {$url}

help-cmd-repo-view = View a repo's info
msg-repo-view-name = {$repo_name}
msg-repo-view-is_fork = Fork of {$parent}
msg-repo-view-is_mirror = Mirror of {$mirror_of}
msg-repo-view-primary_language = Primary language is {$language}
msg-repo-view-stars = {$stars ->
        [one] 1 star
       *[other] {$stars} stars
    }
msg-repo-view-watching = {$watching} watching
msg-repo-view-forks = {$forks ->
        [one] 1 fork
       *[other] {$forks} forks
    }
msg-repo-view-issues = {$issues ->
        [one] 1 issue
       *[other] {$issues} issues
    }
msg-repo-view-prs = {$pull_requests ->
        [one] 1 PR
       *[other] {$pull_requests} PRs
    }
msg-repo-view-releases = {$releases ->
        [one] 1 release
       *[other] {$releases} releases
    }
msg-repo-view-external_tracker = Issue tracker is at {$url}
msg-repo-view-url = View online at {$url}

help-cmd-repo-readme = View a repo's README
msg-repo-readme-none = Repo does not have a README

help-cmd-repo-clone = Clone a repo's code locally
help-arg-repo-clone-ssh = Clone the repo over SSH instead of HTTP(S)
help-arg-repo-clone-identity_file = An SSH key file to use when cloning over SSH
msg-repo-clone-preparing = {"   "}Preparing...
msg-repo-clone-downloading = {" "}Downloading... {NUMBER($percent, maximumFractionDigits: 2)}% ({NUMBER($size, maximumFractionDigits: 2)}{$units})
msg-repo-clone-resolving = {"   "}Resolving... {NUMBER($percent, maximumFractionDigits: 2)}%
msg-repo-clone-finishing_up = Finishing up...
msg-repo-clone-success = Cloned {$repo} into {$path}

help-cmd-repo-star = Add a star to a repo
msg-repo-star-success = Starred {$owner}/{$repo}!

help-cmd-repo-unstar = Take away a star from a repo
msg-repo-unstar-success = Removed star from {$owner}/{$repo}!

help-cmd-repo-star_status = Check your current starring status
help-arg-repo-star_status-list = List all starred repos instead of checking status
msg-repo-star-already_starred = You already starred this repo
msg-repo-unstar-already_unstarred = You already don't star this repo
msg-repo-star_status-starred = You have starred {$owner}/{$repo}
msg-repo-star_status-unstarred = You have not starred {$owner}/{$repo}
msg-repo-star_status-list-header = You star {$count} { $count ->
        [one] repo
        *[other] -> repos
    }
msg-repo-star_status-list-repo = Starred {$owner}/{$repo}

help-cmd-repo-delete = Delete a repository
help-cmd-repo-delete-long =
    Delete a repository

    This cannot be undone!
msg-repo-delete-confirmation_prompt = Are you sure you want to delete {$owner}/{$name}? (y/N)
    .yes =
        Yes
        yes
        Y
        y
    .no =
        No
        no
        N
        n
msg-repo-delete-success = Deleted {$owner}/{$repo}
msg-repo-delete-cancelled = Did not delete

help-cmd-repo-browse = Open a repository's page in your browser

help-cmd-repo-labels = Manage a repo's issue labels

help-cmd-repo-labels-view = Show a repo's labels
help-arg-repo-labels-view-archived = Show archived labels
msg-repo-label-view-archived = (archived)
msg-repo-label-view-no_description = (no description)

help-cmd-repo-labels-create = Create a new label
help-arg-repo-labels-create-name = Name of the new label. You may include a '/' here to namespace the label
help-arg-repo-labels-create-color = Color of the new label in hexadecimal format
help-arg-repo-labels-create-description = A description for the new label. If no argument is given, open the editor
help-arg-repo-labels-create-exclusive = Make this label exclusive with other labels in the same namespace
help-arg-repo-labels-create-archived = Create an archived label
msg-repo-label-create-success = Successfully created label {$label}

help-cmd-repo-labels-delete = Delete a label
help-arg-repo-labels-delete-id = The ID or name of the label to delete
msg-repo-label-delete-success = Successfully deleted label {$label}

help-cmd-repo-labels-edit = Edit a label
help-arg-repo-labels-edit-id = The ID or name of the label to edit
help-arg-repo-labels-edit-name = New name for the label
help-arg-repo-labels-edit-color = New color for the label
help-arg-repo-labels-edit-description = New description for the label. If no argument is given, open the editor
help-arg-repo-labels-edit-exclusive = New exclusive status
help-arg-repo-labels-edit-archived = New archived status
msg-repo-label-edit-success = Edited label: {$label}

help-cmd-repo-edit = Edit a repository's properties
help-arg-repo-edit-archived = Archive or unarchive
help-arg-repo-edit-default_branch = Set the default branch
help-arg-repo-edit-description = Set the description
help-arg-repo-edit-enable_prune = Remove obsolete remote-tracking references when mirroring
help-arg-repo-edit-mirror_interval = Set the interval for push mirrors. Use a string like 8h30m0s
help-arg-repo-edit-name = Set the repo's name
help-arg-repo-edit-private = Set this repository's private status
help-arg-repo-edit-template = Set if this repository should be a template repository
help-arg-repo-edit-website = Set a URL for this repository's website
help-arg-repo-edit-avatar = Path of the image to set the repository's avatar to
help-arg-repo-edit-unset_avatar = Remove the repo's currently set avatar
msg-repo-edit-avatar_file_not_found = { $path } does not exist.

help-cmd-repo-units = Manage a repo's units

help-cmd-repo-units-issues = Manage the issues unit
help-arg-repo-units-issues-enable = Enable or disable issues

help-cmd-repo-units-prs = Manage the pull requests unit
help-arg-repo-units-prs-enable = Enable or disable pull requests
help-arg-repo-units-prs-allow_fast_forward_only_merge = Allow fast-forward only merging
help-arg-repo-units-prs-allow_manual_merge = Allow manual merging
help-arg-repo-units-prs-allow_merge_commits = Allow merge commits
help-arg-repo-units-prs-allow_rebase = Allow rebase merging
help-arg-repo-units-prs-allow_rebase_explicit = Allow rebase merging with explicit merge commits
help-arg-repo-units-prs-allow_rebase_update = Allow updating PR branches by rebase
help-arg-repo-units-prs-allow_squash_merge = Allow squash merging
help-arg-repo-units-prs-autodetect_manual_merge = Automatically detect manual merges
help-arg-repo-units-prs-default_allow_maintainer_edit = Allow maintainer edits by default
help-arg-repo-units-prs-default_delete_branch_after_merge = Delete branch after merge by default
help-arg-repo-units-prs-default_merge_style = Default merge style
help-arg-repo-units-prs-default_update_style = Default update style
help-arg-repo-units-prs-ignore_whitespace_conflicts = Ignore whitespace merge conflicts

help-cmd-repo-units-actions = Manage the actions unit
help-arg-repo-units-actions-enable = Enable or disable actions

help-cmd-repo-units-wiki = Manage the wiki unit
help-arg-repo-units-wiki-enable = Enable or disable the wiki
help-arg-repo-units-wiki-branch = Set the branch used for the wiki
help-arg-repo-units-wiki-external_url = Set the URL for an external wiki
help-arg-repo-units-wiki-external_url-long =
    Set the URL for an external wiki

    If no URL is given, the external wiki is instead disabled.
help-arg-repo-units-wiki-globally_editable = Set the globally editable state of the wiki

help-cmd-repo-units-packages = Manage the packages unit
help-arg-repo-units-packages-enable = Enable or disable the package registry

help-cmd-repo-units-projects = Manage the projects unit
help-arg-repo-units-projects-enable = Enable or disable the project board

help-cmd-repo-units-releases = Manage the releases unit
help-arg-repo-units-releases-enable = Enable or disable releases

help-cmd-user-search = Search for a user by username
help-arg-user-search-query = The name to search for
msg-user-search-page_zero = There is no page 0
msg-user-search-fail = Search failed
msg-user-search-none = No users matched that query
msg-user-search-page_too_high = {$total_pages ->
        [one] There is only 1 page
       *[other] There are only {$total_pages} pages
    }
msg-user-search-footer =
    Showing {STYLE("bold")}{$first_index}{-dash}{$last_index}{STYLE("reset")} of {STYLE("bold")}{$total_results}{STYLE("reset")} results ({$page}/{$total_pages})
    {$more ->
        [yes] View more with the --page flag
       *[no] {""}
    }

help-cmd-user-view = View a user's profile page
help-arg-user-view-user = The name of the user to view
help-arg-user-view-user-long =
    The name of the user to view

    Omit to view your own page.
msg-user-view-header = {STYLE("bright-cyan", "bold")}{$username}{STYLE("reset")} {OPT($pronouns) ->
       *[none] {""}
        [some] {STYLE("light-grey")} {-dash} {STYLE("bold")}{$pronouns}{STYLE("reset")}
    }
    {$followers ->
        [one] {STYLE("bold")}1{STYLE("reset")} follower
       *[other] {STYLE("bold")}{$followers}{STYLE("reset")} followers
    } {-dash} {STYLE("bold")}{$following}{STYLE("reset")} following
    {OPT($website) ->
       *[none] {OPT($email) ->
           *[none] {""}
            [some] {STYLE("bold")}{$email}{STYLE("reset")}
        }
        [some] {OPT($email) ->
           *[none] {STYLE("bold")}{$website}{STYLE("reset")}
            [some] {STYLE("bold")}{$website}{STYLE("reset")} {-dash} {STYLE("bold")}{$email}{STYLE("reset")}
        }
    }
msg-user-view-joined_on = Joined on {STYLE("bold")}{DATETIME($joined, dateStyle: "medium")}{STYLE("reset")}

help-cmd-user-browse = Open a user's profile page in your browser
help-arg-user-browse-user = The name of the user to open in your browser
help-arg-user-browse-user-long =
    The name of the user to open in your browser

    Omit to view your own page.

help-cmd-user-follow = Follow a user
help-arg-user-follow-user = The name of the user to follow
msg-user-follow-success = Followed {$username}

help-cmd-user-unfollow = Unfollow a user
help-arg-user-unfollow-user = The name of the user to unfollow
msg-user-unfollow-success = Unfollowed {$username}

help-cmd-user-following = List everyone a user's follows
help-arg-user-following-user = The name of the user whose follows to list
help-arg-user-following-user-long =
    The name of the user whose follows to list

    Omit to view your own follows.
msg-user-following-none-other = {$user} isn't following anyone
msg-user-following-none-self = You aren't following anyone
msg-user-following-other = {$user} is following:
msg-user-following-self = You are following:

help-cmd-user-followers = List a user's followers
help-arg-user-followers-user = The name of the user whose followers to list
help-arg-user-followers-user-long =
    The name of the user whose followers to list

    Omit to view your own followers.
msg-user-followers-none-other = {$user} has no followers
msg-user-followers-none-self = You have no followers :(
msg-user-followers-other = {$user} is followed by:
msg-user-followers-self = You are followed by:

help-cmd-user-block = Block a user
help-arg-user-block-user = The name of the user to block
msg-user-block-success = Blocked {$user}

help-cmd-user-unblock = Unblock a user
help-arg-user-unblock-user = The name of the user to unblock
msg-user-unblock-success = Unblocked {$user}

help-cmd-user-repos = List a user's repositories
help-arg-user-repos-user = The name of the user whose repos to list
help-arg-user-repos-user-long =
    The name of the user whose repos to list

    Omit to view your own repos.
help-arg-user-repos-starred = List starred repos instead of owned repos
help-arg-user-repos-sort = Method by which to sort the list
help-arg-user-repos-page = Page of repos to get
msg-user-repos-none-starred-other = {$name} has not starred any repos
msg-user-repos-none-starred-self = You have not starred any repos
msg-user-repos-none-other = {$name} does not own any repos
msg-user-repos-none-self = You do not own any repos
msg-user-repos-list_footer =
    Showing {STYLE("bold")}{$first_index}{-dash}{$last_index}{STYLE("reset")} of {STYLE("bold")}{$total_results}{STYLE("reset")} results ({$page}/{$total_pages})
    {$more ->
        [yes] View more with the --page flag
       *[no] {""}
    }

help-cmd-user-orgs = List the organizations a user is a member of
help-arg-user-orgs-user = The name of the user to view org membership of
help-arg-user-orgs-user-long =
    The name of the user to view org membership of

    Omit to view your own orgs.
msg-user-orgs-none-other = {$user} is not a member of any organizations
msg-user-orgs-none-self = You are not a member of any organizations
msg-user-orgs-count = {$organizations ->
        [one] 1 organization
       *[other] {$organizations} organizations
    }

help-cmd-user-activity = List a user's recent activity
help-arg-user-activity-user = The name of the user to view the activity of
help-arg-user-activity-user-long =
    The name of the user to view the activity of

    Omit to view your own activity.
msg-activity-created_fork = {STYLE("bold")}{$actor}{STYLE("reset")} forked repository {STYLE("bold", "yellow")}{$parent_repo_name}{STYLE("reset")} to {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-created_mirror = {STYLE("bold")}{$actor}{STYLE("reset")} created mirror {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-created_repo = {STYLE("bold")}{$actor}{STYLE("reset")} created repository {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-renamed_repo = {STYLE("bold")}{$actor}{STYLE("reset")} renamed repository from {STYLE("bold", "yellow")}\"{$old_name}\"{STYLE("reset")} to {STYLE("bold", "yellow")}{$new_name}{STYLE("reset")}
msg-activity-starred_repo = {STYLE("bold")}{$actor}{STYLE("reset")} starred repository {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-watched_repo = {STYLE("bold")}{$actor}{STYLE("reset")} watched repository {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-pushed_commit = {STYLE("bold")}{$actor}{STYLE("reset")} pushed to {STYLE("bold", "bright-cyan")}{$branch}{STYLE("reset")} on {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-created_issue = {STYLE("bold")}{$actor}{STYLE("reset")} opened issue {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-created_pr = {STYLE("bold")}{$actor}{STYLE("reset")} created pull request {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-transferred_repo = {STYLE("bold")}{$actor}{STYLE("reset")} transferred repository {STYLE("bold", "yellow")}\"{$old_name}\"{STYLE("reset")} to {STYLE("bold", "yellow")}{$new_name}{STYLE("reset")}
msg-activity-pushed_tag = {STYLE("bold")}{$actor}{STYLE("reset")} pushed tag {STYLE("bold", "bright-cyan")}{$tag_name}{STYLE("reset")} to {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-commented_issue = {STYLE("bold")}{$actor}{STYLE("reset")} commented on issue {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-merged_pr = {STYLE("bold")}{$actor}{STYLE("reset")} merged pull request {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-closed_issue = {STYLE("bold")}{$actor}{STYLE("reset")} closed issue {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-reopened_issue = {STYLE("bold")}{$actor}{STYLE("reset")} reopened issue {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-closed_pr = {STYLE("bold")}{$actor}{STYLE("reset")} closed pr {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-reopened_pr = {STYLE("bold")}{$actor}{STYLE("reset")} reopened pr {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-deleted_tag = {STYLE("bold")}{$actor}{STYLE("reset")} deleted tag {STYLE("bold", "bright-cyan")}{$tag_name}{STYLE("reset")} from {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-deleted_branch = {STYLE("bold")}{$actor}{STYLE("reset")} deleted branch {STYLE("bold", "bright-cyan")}{$branch}{STYLE("reset")} from {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}
msg-activity-approved_pr = {STYLE("bold")}{$actor}{STYLE("reset")} approved {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-rejected_pr = {STYLE("bold")}{$actor}{STYLE("reset")} suggested changes for {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-commented_pr = {STYLE("bold")}{$actor}{STYLE("reset")} commented on pull request {STYLE("bold", "yellow")}{$repo_name}#{$number}{STYLE("reset")}
msg-activity-created_release = {STYLE("bold")}{$actor}{STYLE("reset")} created release {STYLE("bold", "bright-cyan")}{$release_name}{STYLE("reset")} on {STYLE("bold", "yellow")}{$repo_name}{STYLE("reset")}

help-cmd-user-edit = Edit your user settings

help-cmd-user-edit-bio = Set your bio
help-arg-user-edit-bio-content = The new description. Leave this out to open your editor

help-cmd-user-edit-name = Set your full name
help-arg-user-edit-name-name = The new name
help-arg-user-edit-name-unset = Remove your name from your profile
msg-user-edit-name-removal_hint = Use --unset to remove your name from your profile

help-cmd-user-edit-pronouns = Set your pronouns
help-arg-user-edit-pronouns-pronouns = The new pronouns
help-arg-user-edit-pronouns-unset = Remove your pronouns from your profile
msg-user-edit-pronouns-removal_hint = Use --unset to remove your pronouns from your profile

help-cmd-user-edit-location = Set your location
help-arg-user-edit-location-location = The new location
help-arg-user-edit-location-unset = Remove your location from your profile
msg-user-edit-location-removal_hint = Use --unset to remove your location from your profile

help-cmd-user-edit-activity = Set your activity visibility
help-arg-user-edit-activity-visibility = The visibility of your activity

help-cmd-user-edit-email = Manage the email addresses associated with your account
help-arg-user-edit-email-visibility = Set the visibility of your email address
help-arg-user-edit-email-add = Add a new email address
help-arg-user-edit-email-rm = Remove an email address

help-cmd-user-edit-website = Set your linked website
help-arg-user-edit-website-url = Your website URL
help-arg-user-edit-website-unset = Remove your website from your profile
msg-user-edit-website-removal_hint = Use --unset to remove your website from your profile

help-cmd-user-key = Manage SSH keys

help-cmd-user-key-list = List your SSH keys
help-arg-user-key-list-verbose = Show detailed information about every key
msg-user-key-list-count = total keys: {$keys}
msg-user-key-list-header = {STYLE("bold")}Key {STYLE("bright-magenta")}{$id}{STYLE("reset")}
msg-user-key-list-title = {STYLE("bold")}Title:{STYLE("reset")}       {STYLE("bright-cyan")}{$title}{STYLE("reset")}
msg-user-key-list-created_at = {STYLE("bold")}Created At:{STYLE("reset")}  {STYLE("bright-cyan")}{DATETIME($created_at, dateStyle: "short", timeStyle: "medium")}{STYLE("reset")}
msg-user-key-list-type = {STYLE("bold")}Type:{STYLE("reset")}        {STYLE("bright-cyan")}{$key_type}{STYLE("reset")}
msg-user-key-list-fingerprint = {STYLE("bold")}Fingerprint:{STYLE("reset")} {STYLE("bright-cyan")}{$fingerprint}{STYLE("reset")}

help-cmd-user-key-view = View an SSH key
help-arg-user-key-view-id = The ID of the key to view as shown in `user key list`

help-cmd-user-key-delete = Delete an SSH key
help-arg-user-key-delete-id = The ID of the key to delete as shown in `user key list`
msg-user-key-delete-success = successfully deleted key with ID {$id}

help-cmd-user-key-upload = Upload an SSH key
help-arg-user-key-upload-keyfile = Path to the key file or '-' to read from stdin. If omitted, will try to guess
help-arg-user-key-upload-title = The title of the key. If omitted, will try to guess from the file content
help-arg-user-key-upload-force = If provided, will skip checks against accidentally uploading private keys
help-arg-user-key-upload-read_only = If provided, the new key will only have read access
msg-user-key-upload-home_not_found = Couldn't locate home directory. Please provide an explicit path for the key file.
msg-user-key-upload-keys_not_found = No keys found.
msg-user-key-upload-confirm_key_file_prompt =
        Guessed key file: {$path}
        Does this look good? [Y/N]
    .yes =
        Yes
        yes
        Y
        y
    .no =
        No
        no
        N
        n
msg-user-key-upload-title_unconfirmed = Title was not confirmed
msg-user-key-upload-file_unconfirmed = File path was not confirmed
msg-user-key-add-file_unconfirmed = User didn't confirm guessed key file.
msg-user-key-add-unexpected_extension =
    '{$path}' doesn't end in '.pub'. Are you sure this isn't a private key?
     If you want to proceed anyways, add --force.
msg-user-key-add-invalid_key =
    '{$path}' looks like a private key or invalid data!
     If you want to proceed anyways, add --force.
msg-user-key-add-no_title = Couldn't guess key title, please provide one explicitly and check your key file.
msg-user-key-upload-confirm_key_title_prompt =
        Guessed title: {STYLE("bright-cyan")}{$title}{STYLE("reset")}
        Does this look good? [Y/N]
    .yes =
        Yes
        yes
        Y
        y
    .no =
        No
        no
        N
        n
msg-user-key-add-title_unconfirmed = User didn't confirm guessed title.
msg-user-key-add-success = Key created successfully!

help-cmd-user-gpg = Manage GPG keys

help-cmd-user-gpg-list = List your GPG keys
help-arg-user-gpg-list-verbose = Show detailed information about every key
msg-user-gpg-list-count = total keys: {$keys}
msg-user-gpg-list-header = {STYLE("bold")}Key {STYLE("bright-magenta")}{$id}{STYLE("reset")}
msg-user-gpg-list-key_id = {STYLE("bold")}Key ID:{STYLE("reset")}              {STYLE("bright-cyan")}{$key_id}{STYLE("reset")}
msg-user-gpg-list-can_sign = {STYLE("bold")}Can Sign:{STYLE("reset")}            {$can_sign ->
        [yes] {STYLE("bright-green")}true{STYLE("reset")}
       *[no] {STYLE("bright-red")}false{STYLE("reset")}
    }
msg-user-gpg-list-can_encrypt_comms = {STYLE("bold")}Can Encrypt Comms:{STYLE("reset")}   {$can_encrypt_comms ->
        [yes] {STYLE("bright-green")}true{STYLE("reset")}
       *[no] {STYLE("bright-red")}false{STYLE("reset")}
    }
msg-user-gpg-list-can_encrypt_storage = {STYLE("bold")}Can Encrypt Storage:{STYLE("reset")} {$can_encrypt_storage ->
        [yes] {STYLE("bright-green")}true{STYLE("reset")}
       *[no] {STYLE("bright-red")}false{STYLE("reset")}
    }
msg-user-gpg-list-can_certify = {STYLE("bold")}Can Certify:{STYLE("reset")}         {$can_certify ->
        [yes] {STYLE("bright-green")}true{STYLE("reset")}
       *[no] {STYLE("bright-red")}false{STYLE("reset")}
    }
msg-user-gpg-list-verified = {STYLE("bold")}Verified:{STYLE("reset")}            {$verified ->
        [yes] {STYLE("bright-green")}true{STYLE("reset")}
       *[no] {STYLE("bright-red")}false{STYLE("reset")}
    }
msg-user-gpg-list-email = {STYLE("bright-cyan")}{$email}{STYLE("reset")} {$verified ->
        [yes] verified
       *[no] not verified
    }
msg-user-gpg-list-subkey = {STYLE("bold")}Subkey {STYLE("bright-magenta")}{$id}{STYLE("reset")}:

help-cmd-user-gpg-view = View a GPG key
help-arg-user-gpg-view-id = The ID of the GPG key to view as shown in `user gpg list`

help-cmd-user-gpg-upload = Upload a GPG key
help-arg-user-gpg-upload-key = The key to add. This can be anything the GPG CLI recognizes such as an email associated with the key or the key ID
help-arg-user-gpg-upload-no_verify = Skip the verification step. With this disabled, you can only add keys with emails associated with your account
msg-user-gpg-upload-exporting = Exporting key...
msg-user-gpg-upload-export_failed = Failed to export key. {OPT($status_code) ->
       *[none] {""}
        [some] GPG status: {$status_code}
    }
msg-user-gpg-upload-success = Key successfully added!

help-cmd-user-gpg-verify = Verifies a GPG key
help-cmd-user-gpg-verify-long =
    Verifies a GPG key

    You need to have the to-be-verified key installed locally in order to
    sign some data with it.
    This command requires `gpg` to be installed.
help-arg-user-gpg-verify-id = The ID of the GPG key to verify as shown in `user gpg list`
msg-user-gpg-verify-fetching_token = Fetching verification token...
msg-user-gpg-verify-signing_token = Signing verification token with key '{$key_name}'...
msg-user-gpg-verify-signing_failed = Failed to sign verification token. {OPT($status_code) ->
       *[none] {""}
        [some] GPG status: {$status_code}
    }
msg-user-gpg-verify-key_to_verify = Verifying this key:
msg-user-gpg-verify-success = Verification successful!

help-cmd-user-gpg-delete = Delete a GPG key. This will un-verify all commits signed with that key!
help-arg-user-gpg-delete-id = The ID of the GPG key to delete as shown in `user gpg list`
help-arg-user-gpg-delete-force = Don't ask for confirmation
msg-user-gpg-delete-confirmation_prompt =
        Deleting a GPG key will cause all commits signed by that key to become unverified! Continue?
    .yes =
        Yes
        yes
        Y
        y
    .no =
        No
        no
        N
        n
msg-user-gpg-delete-unconfirmed = User aborted process.
msg-user-gpg-delete-success = Key with ID {$id} deleted successfully.

help-cmd-release-create = Create a new release
help-arg-release-create-create_tag = Create a new corresponding tag for this release. Defaults to release's name
help-arg-release-create-tag = Pre-existing tag to use
help-arg-release-create-tag-long =
    Pre-existing tag to use

    If you need to create a new tag for this release, use `--create-tag`
help-arg-release-create-attach = Include a file as an attachment
help-arg-release-create-attach-long =
    Include a file as an attachment

    `--attach=<FILE>` will set the attachment's name to the file name
    `--attach=<FILE>:<ASSET>` will use the provided name for the attachment
help-arg-release-create-body = Text of the release body
help-arg-release-create-body-long =
    Text of the release body

    Using this flag without an argument will open your editor.
msg-release-create-must_specify_tag = must select tag with `--tag` or `--create-tag`
msg-release-create-tag_flags_conflict =`--tag` and `--create-tag` are mutually exclusive; please pick just one
msg-release-create-success = Created release {$name}

help-cmd-release-edit = Edit a release's info
help-arg-release-edit-tag = Corresponding tag for this release
help-arg-release-edit-body = Text of the release body
help-arg-release-edit-body-long =
    Text of the release body

    Using this flag without an argument will open your editor.

help-cmd-release-delete = Delete a release

help-cmd-release-list = List all the releases on a repo

help-cmd-release-view = View a release's info

help-cmd-release-browse = Open a release in your browser

help-cmd-release-asset = Commands on a release's attached files

help-cmd-release-asset-create = Create a new attachment on a release

help-cmd-release-asset-delete = Remove an attachment from a release

help-cmd-release-asset-download = Download an attached file
help-cmd-release-asset-download-long =
    Download an attached file

    Use `source.zip` or `source.tar.gz` to download the repo archive


msg-release-list-entry = {$name} {$state ->
       *[neither] {""}
        [draft] (draft)
        [prerelease] (prerelease)
        [both] (draft, prerelease)
    }

msg-release-view-header = {$name}
    By {$author} on {DATETIME($created_at, dateStyle: "long")}

msg-release-asset-create-success = Added attachment `{$asset}` to {$release}

msg-release-asset-delete-success = Removed attachment `{$asset}` from {$release}

msg-release-asset-download-success = { OPT($file) ->
       *[none] Downloaded {$asset}
        [some] Downloaded {$asset} into {$file}
    }

help-cmd-tag-create = Create a new tag
help-arg-tag-create-body = Text of the tag's message
help-arg-tag-create-body-long =
    Text of the tag's message

    Using this flag without an argument will open your editor.
msg-tag-create-success = created tag {$name}

help-cmd-tag-delete = Delete a tag
msg-tag-delete-success = deleted tag {$name}

help-cmd-tag-list = List all the tags on a repo

help-cmd-tag-view = View a tag's info

help-arg-version-check = Checks for updates
msg-version-update_check-hint = Check for a new version with `fj version --check`
msg-version-update_check-current = Up to date!
msg-version-update_check-behind =
    New version available: {$new_version}
    Get it at {$url}
msg-version-update_check-ahead = You are ahead of the latest published version

help-arg-wiki-clone-ssh = Clone the repo over SSH instead of HTTP(S)
help-arg-wiki-clone-identity_file = An SSH key file to use when cloning over SSH
msg-wiki-clone-success = Cloned {$repo}'s wiki into {$path}

msg-auth-login-oauth-login-open-fail = Unable to process OAuth login due to an error

msg-repo-watch-success = You are now watching {$owner}/{$repo}
msg-repo-watch-already_subscribed = You already watch this repo
msg-repo-unwatch-already_unsubscribed = You already don't watch this repo
msg-repo-unwatch-success = You no longer watch {$owner}/{$repo}
msg-repo-watch_status-subscribed = You are subscribed to {$owner}/{$repo}
msg-repo-watch_status-unsubscribed = You are not subscribed to {$owner}/{$repo}
msg-repo-watch_status-list-header = You are subscribed to {$count} repos
msg-repo-watch_status-list-repo = Subscribed to {$owner}/{$repo}
help-cmd-repo-watch = Subscribe to a repo
help-cmd-repo-unwatch = Unsubscribe from a repo
help-cmd-repo-watch_status = Check your current watch status
help-arg-repo-watch_status-list = List all watched repos instead of checking status

help-arg-cwd = Sets the working directory to <CWD>

msg-project-dir-not-found = Could not find project directory for fj
msg-old-key-file-read =
    Note: Reading from the keys file in the old location.
        That location is deprecated. The keys file will be saved to the new location.
msg-save-migrated-key-file-fail = 
    {STYLE("bold", "yellow")}Could not migrate key file to the new location!
    Please ensure, fj can write to {$path}. The old file has not been modified.{STYLE("reset")}

help-cmd-milestone-search = Search for milestones
help-arg-milestone-search-state = Filter milestones by state
help-arg-milestone-search-title = Filter milestones by title
help-cmd-milestone-create = Create a new milestone
help-arg-milestone-create-title = Title of the milestone to create
help-arg-milestone-create-description = Description of the milestone to create. Omit to invoke editor
help-arg-milestone-create-state = State of the milestone to create
help-cmd-milestone-view = View a milestone
help-arg-milestone-view-title = Title or ID of the milestone to view
help-cmd-milestone-edit = Edit a milestone
help-arg-milestone-edit-title = Title of the milestone to edit
help-arg-milestone-edit-description = New description for the milestone
help-arg-milestone-edit-state = New state for the milestone
help-arg-milestone-edit-new_title = New title for the milestone
help-cmd-milestone-delete = Delete a milestone
help-arg-milestone-delete-title = Title or ID of the milestone to delete

msg-milestone-search-total = {$milestones ->
        [one] 1 milestone
       *[other] {$milestones} milestones
    }
msg-milestone-search-entry = {$title} { $state ->
       *[open] ({STYLE("green")}open{STYLE("reset")})
        [closed] ({STYLE("red")}closed{STYLE("reset")})
    } {$open} open, {$closed} closed
msg-milestone-view =
    {STYLE("bold")}{$title}{STYLE("reset")} { $state ->
       *[open] ({STYLE("green")}open{STYLE("reset")})
        [closed] ({STYLE("red")}closed{STYLE("reset")})
    }
    {STYLE("bright-blue")}{$open} open, {$closed} closed{STYLE("reset")}
    created {$created_at}, updated {$updated_at}
    { OPT($due_on) ->
        [none] no due date
       *[some] due: {$due_on}
    }{ OPT($description) ->
        [none] {""}
       *[some] {""}

       {$description}
    }
msg-milestone-deleted = Milestone deleted
msg-milestone-not_found = Could not find the specified milestone

# Not in fj
msg-release-asset-download-web_page = Warning: the server sent a web page instead of `{$asset}`, probably to check that you're not a bot. That page is what was saved. A browser can get the file:

# fjerb's own: what fj's help leaves blank
own-help-host = The Forgejo to talk to, such as codeberg.org
own-help-style = How the output looks
own-help-cmd-repo = Repositories: make, look at, clone, change and delete them
own-help-repo-create-repo = The name of the new repository, without an owner: it's yours. `org repo create` makes one for an organization
own-help-description = What the repository is about, in a line
own-help-private = Only those who are given access can see it
own-help-for = For this account instead of yours. For administrators
own-help-user-key-for = Those of this account instead of yours
own-help-repo = The repository, as [HOST/]OWNER/NAME
own-help-repo-fork-name = A name for the fork, instead of the same one
own-help-repo-view-name = The repository, as [HOST/]OWNER/NAME
own-help-repo-readme-name = The repository, as [HOST/]OWNER/NAME
own-help-repo-clone-path = The directory for it, instead of one with the repository's name
own-help-repo-browse-name = The repository, as [HOST/]OWNER/NAME
own-help-cmd-issue = Issues
own-help-issue-edit-issue = The issue to edit
own-help-issue-edit-title-new_title = The new title. Without it, your editor opens
own-help-issue-edit-body-new_body = The new text. Without it, your editor opens
own-help-issue-edit-comment-idx = Which comment, counted from 0
own-help-issue-edit-comment-new_body = The new text. Without it, your editor opens
own-help-new_milestone = The milestone, by its title or number
own-help-unset = Take it out of its milestone
own-help-query = Words to search for
own-help-labels = Only those with these labels, separated by commas
own-help-creator = Only those that this user has made
own-help-assignee = Only those that this user is assigned to
own-help-wiki-page = The name of the page
own-help-issue-view-comment-idx = Which comment, counted from 0
own-help-issue-browse-id = The issue
own-help-cmd-pr = Pull requests
own-help-pr-create-body_file = The file to read the text from; `-` is standard input
own-help-pr = The pull request, instead of the one of the branch that is checked out
own-help-cmd-milestone = Milestones
own-help-cmd-wiki = The wiki of a repository
own-help-cmd-wiki-contents = List the pages
own-help-cmd-wiki-view = Show a page
own-help-cmd-wiki-clone = Clone the wiki, which is a git repository of its own
own-help-wiki-clone-path = The directory for it, instead of one with the repository's name and `-wiki`
own-help-cmd-wiki-browse = Open a page in your browser
own-help-cmd-actions = Forgejo Actions: tasks, variables, secrets, and starting a workflow
own-help-cmd-whoami = Say who is signed in, and where
own-help-cmd-auth = Sign in and out
own-help-auth-logout-host = The host to sign out from, as `auth list` writes it
own-help-cmd-release = Releases and their attached files
own-help-release-name = The name of the release, which can be another one than its tag
own-help-release-create-branch = The branch or commit that `--create-tag` puts the tag on
own-help-release-create-draft = Don't publish it yet
own-help-release-create-prerelease = Mark it as not ready for production
own-help-release-edit-rename = A new name
own-help-release-delete-by_tag = The name is that of the tag
own-help-release-list-include_prerelease = Also prereleases
own-help-release-list-include_draft = Also drafts
own-help-release-view-by_tag = The name is that of the tag
own-help-release-asset-release = The name of the release
own-help-release-asset-create-path = The file to attach
own-help-release-asset-create-name = A name for it, instead of the file's own
own-help-release-asset-asset = The name of the attached file
own-help-release-asset-download-output = The file to write, instead of one with the same name here. It must not exist yet
own-help-cmd-tag = Tags
own-help-tag-name = The name of the tag
own-help-tag-create-branch = The branch or commit to put it on, instead of the default branch
own-help-cmd-user = Users, and your own profile and keys
own-help-page_number = Which page of the results
own-help-cmd-org = Organizations
own-help-cmd-org-team = The teams of an organization
own-help-org-team-view-list_permissions = Also what the team may do
own-help-org-team-edit-new_name = A new name
own-help-cmd-org-team-repo = What repositories a team can access
own-help-cmd-org-team-member = Who is in a team
own-help-cmd-org-label = The labels that all repositories of an organization share
own-help-cmd-org-repo = The repositories of an organization
own-help-org-repo-create-repo = The name of the new repository
own-help-cmd-version = Print the version
own-help-version-verbose = Also how it was built, and what it calls itself to servers
own-help-cmd-completion = Print a script that lets a shell complete commands and options
own-help-completion-bin_name = The name the program is started by, when it's another one
own-help-release-browse-name = The name of the release. Without it, the page with all of them opens
own-help-auth-use_ssh = Whether to use SSH for the instance; yes when left out
own-help-release-edit-draft = Whether it's a draft, which only those who can write to the repository see
own-help-release-edit-prerelease = Whether it's a prerelease, not ready for production
own-help-completion-shell = The shell to make the script for
own-help-repo-migrate-name = The name of the new repository, with its owner in front when that isn't you
own-help-json = Print Forgejo's answer as JSON, for scripts
own-help-cmd-api = Ask Forgejo's API anything, also what has no command here
own-help-api-path = The address, such as /repos/OWNER/NAME/branches, with its ?query if it has one. {"{owner}"} and {"{repo}"} are filled in
own-help-api-method = GET, POST, PUT, PATCH, DELETE or HEAD. By default GET, or POST when something is sent
own-help-api-field = KEY=VALUE: a text to send, in the body or, with GET, in the query. Can be repeated
own-help-api-json_field = KEY=JSON: the same for a value that isn't text: a number, true, null, a list, an object. Can be repeated
own-help-api-input = A file to send as the body; - is standard input
own-help-api-all = Every page of a list, as one
own-help-api-include = Print the status and the headers of the answer too
own-help-api-repo = The repository that {"{owner}"} and {"{repo}"} stand for, as [HOST/]OWNER/NAME, instead of the one here
own-help-cmd-runs = What Actions did: look at runs, read their logs, run them again
own-help-cmd-runs-list = List the runs, the newest first
own-help-runs-list-status = Only those that are like this
own-help-runs-list-branch = Only those of this branch
own-help-runs-list-workflow = Only those of this workflow, named by its file, such as ci.yml
own-help-runs-list-event = Only those that this event started, such as push or pull_request
own-help-runs-list-commit = Only those of this commit, given in full
own-help-cmd-runs-view = Show a run and its jobs, with the steps of those that failed
own-help-run = The number of the run. Left out: the newest of the branch that is checked out or, with --repo, of the repository
own-help-run-number = The number of the run
own-help-runs-view-steps = The steps of every job
own-help-runs-view-wait = Wait until the run is finished. The exit status is 1 if it didn't succeed
own-help-cmd-runs-logs = Print the logs of a run's jobs
own-help-runs-logs-job = Only this job, by its name or id
own-help-runs-logs-failed = Only the jobs that failed
own-help-runs-logs-follow = Go on until the jobs are finished. The exit status is 1 if they didn't succeed
own-help-runs-logs-time = Leave the time at the start of each line
own-help-cmd-runs-rerun = Run it again. The Forgejo has to be version 17 or later
own-help-runs-rerun-job = Only this job and those that need it, by its name or id
own-help-runs-rerun-failed = Only the jobs that failed or were cancelled, and those that need them
own-help-cmd-runs-cancel = Stop a run that isn't finished
own-help-cmd-runs-delete = Delete a run that is finished, with its logs
own-help-cmd-runs-browse = Open a run in your browser
own-help-cmd-artifacts = Files that runs left behind
own-help-cmd-artifacts-list = List the artifacts
own-help-artifacts-list-run = Only those of the run with this number
own-help-cmd-artifacts-download = Download an artifact, as a ZIP file
own-help-artifact-name = The artifact's name. If there are several, the newest one is meant
own-help-artifact-run = The one of the run with this number
own-help-artifacts-download-output = The file to write. By default the artifact's name, with .zip
own-help-cmd-artifacts-delete = Delete an artifact
msg-runs-none = No runs
msg-runs-none_on_branch = No runs of the branch {$branch}. Give a run's number, or look at `fj actions runs list`
msg-runs-no_run = There is no run number {$number}
msg-runs-no_job = This run has no job {$job}. It has: {$jobs}
msg-runs-page_number = Page {$page} of {$total}
msg-runs-by = by {$user}
msg-runs-started = Started on {DATETIME($at, dateStyle: "medium", timeStyle: "short")}
msg-runs-needs_approval = Waits for somebody to approve it
msg-runs-no_log = {$job} has no log yet
msg-runs-none_failed = No job failed
msg-runs-rerun = Run {$number} started again
msg-runs-rerun_job = Job {$job} of run {$number} started again
msg-runs-rerun_none = No job failed or was cancelled
msg-runs-rerun_unknown = This Forgejo can't run it again: that needs version 17 or later
msg-runs-cancelled = Run {$number} cancelled
msg-runs-already_finished = Run {$number} was finished already
msg-runs-deleted = Run {$number} deleted
msg-artifacts-none = No artifacts
msg-artifacts-no_such = There is no artifact {$name}
msg-artifacts-expired = expired
msg-artifacts-is_expired = The artifact {$name} has expired: its file is gone
msg-artifacts-name = The artifact's name can't be a file name: say where to write it, with --output
msg-artifacts-downloaded = Downloaded {$name} into {$file}
msg-artifacts-deleted = Artifact {$name} deleted

own-help-cmd-pr-review-unrequest = Take back a request for a review
own-help-pr-review-unrequest-reviewers = The usernames of the users not to ask any longer
own-help-pr-review-unrequest-team = The names of the teams not to ask any longer
own-help-cmd-pr-review-draft = Collect comments, and send them later: `approve`, `request-changes` or `comment` send all of them. Without options, show them
own-help-pr-review-draft-rm = Take out the comment with this id
own-help-pr-review-draft-discard = Throw all of it away
own-help-cmd-pr-review-approve = Approve a pull request
own-help-cmd-pr-review-request-changes = Say what has to change before a pull request can be merged
own-help-cmd-pr-review-comment = Review a pull request without approving it or asking for changes
own-help-pr-review-body = What to say about the whole of it

    Using this flag without an argument will open your editor.
own-help-pr-review-body-changes = What has to change

    Leaving this out will open your editor, unless --body-file is specified.
own-help-pr-review-body-comment = What to say about the whole of it

    Leaving this out will open your editor, unless there is a --body-file or a --line.
own-help-pr-review-body_file = Read that from a file, or from standard input with -
own-help-pr-review-line = Comment on a line: PATH:LINE:TEXT. Can be given several times

    LINE is a number, such as 12, or a range, such as 12-15. ^12 is line 12 as it was before the change, for lines that were removed. The diff has to show the line.
own-help-cmd-pr-review-dismiss = Dismiss a review, so that it doesn't count any longer
own-help-pr-review-dismiss-review = Whose review: the newest one of this user that counts, or the id of one
own-help-pr-review-dismiss-message = Why
own-help-cmd-pr-review-undismiss = Let a dismissed review count again
own-help-pr-review-undismiss-review = Whose review: the newest dismissed one of this user, or the id of one
own-help-cmd-pr-review-delete = Delete a review, with its comments
own-help-pr-review-delete-review = Whose review: a user who has only one here, or the id of one
msg-pr-review-unrequest-success = Took back the request for a review of #{$number}
msg-pr-review-approve-success = Approved #{$number}{$comments ->
        [0] {""}
        [one] , with 1 comment on a line
        *[other] , with {$comments} comments on lines
    }
msg-pr-review-request-changes-success = Requested changes on #{$number}{$comments ->
        [0] {""}
        [one] , with 1 comment on a line
        *[other] , with {$comments} comments on lines
    }
msg-pr-review-comment-success = Reviewed #{$number}{$comments ->
        [0] {""}
        [one] , with 1 comment on a line
        *[other] , with {$comments} comments on lines
    }
msg-pr-review-draft-saved = Not sent yet: your review of #{$number}{$comments ->
        [0] {""}
        [one] , with 1 comment on a line
        *[other] , with {$comments} comments on lines
    }
msg-pr-review-draft-none = You have no unsent review of #{$number}
msg-pr-review-draft-no_comment = Your unsent review has no comment {$id}. It has: {$ids}
msg-pr-review-draft-removed = Took out comment {$id}
msg-pr-review-draft-discarded = Threw away your unsent review of #{$number}
msg-pr-review-no_text = The review has no text, so nothing was sent
msg-pr-review-bad_line = This isn't PATH:LINE:TEXT: {$line}
msg-pr-review-no_file = This pull request doesn't change {$path}. It changes: {$files}
msg-pr-review-no_such_line = {$side ->
        [old] The diff doesn't show line {$line} of {$path} as it was before. It shows: {$lines}
        *[new] The diff doesn't show line {$line} of {$path}. It shows: {$lines}
    }
msg-pr-review-none_of = {$who} has no review on #{$number}
msg-pr-review-nothing_to_dismiss = {$who} has no review here that can be dismissed
msg-pr-review-nothing_dismissed = {$who} has no dismissed review here
msg-pr-review-several = {$who} has several reviews here. Give the id of one: {$reviews}
msg-pr-review-state = {$state ->
        [APPROVED] approved
        [REQUEST_CHANGES] changes requested
        [PENDING] not sent yet
        *[other] comment
    }
msg-pr-review-dismissed = Dismissed the review of {$who} on #{$number}
msg-pr-review-undismissed = The review of {$who} on #{$number} counts again
msg-pr-review-deleted = Deleted the review of {$who} on #{$number}

own-help-pr-create-push = Push the branch first. One that was never pushed always is
own-help-pr-create-update = When there is an open pull request from this branch already, change its title and body to what is given here, instead of making another
own-help-cmd-pr-overview = Show the open pull requests, with their checks and reviews, and whether they can be merged
own-help-pr-overview-base = Only those into this branch
own-help-pr-checkout-track = Give the branch the name it has in the pull request, and let git pull and git push go there
own-help-cmd-pr-update = Bring what is new in the base into the branch of a pull request, on the server
own-help-pr-update-rebase = Rebase the branch, instead of merging the base into it
own-help-cmd-pr-reopen = Open a closed pull request again
own-help-cmd-issue-reopen = Open a closed issue again
own-help-issue-reopen-issue = The issue to open again
own-help-reopen-with_msg = A comment to leave before opening it again
own-help-pr-merge-auto = Merge when the checks have passed that the base branch requires. If it requires none, the first one that passes is enough
own-help-pr-merge-cancel_auto = Take back an earlier --auto
own-help-pr-merge-head_commit = Merge only if this is still the last commit of the pull request, given in full
msg-reopen-success = Opened #{$number} again: "{$title}"
msg-pr-create-pushed = Pushed {$branch} to {$remote}
msg-pr-create-is_base = {$branch} is the branch that the pull request would go into. Make a branch for your commits first
msg-pr-create-ahead = {$commits ->
        [one] 1 commit here isn't pushed
        *[other] {$commits} commits here aren't pushed
    }: use --push to have it all in the pull request
msg-pr-create-exists = There is an open pull request from this branch already: #{$number}. With --update its title and body are changed
msg-pr-create-updated = Updated #{$number}: "{$title}"
msg-pr-create-ask_title = Title: {""}
msg-pr-create-ask_title_guess = Title [{$guess}]: {""}
msg-pr-checkout-no_branch = The branch of this pull request is gone, or it never had one. Without --track it can still be checked out
msg-pr-checkout-diverged = Your branch {$branch} has commits that the pull request doesn't have. Push them, or use --branch-name for another name
msg-pr-merge-scheduled = #{$number} will be merged when its checks have passed
msg-pr-merge-auto_first = {$branch} doesn't require any checks: Forgejo merges as soon as the first one passes, also when others still run or fail. The protection of the branch is where to require them
msg-pr-merge-cancelled = #{$number} won't be merged by itself any more
msg-pr-merge-not_scheduled = #{$number} wasn't going to be merged by itself
msg-pr-update-success = {$head} has everything of {$base} now
msg-pr-update-nothing = {$head} had everything of {$base} already
msg-pr-overview-none = No open pull requests
msg-pr-overview-draft = draft
msg-pr-overview-no_checks = no checks
msg-pr-overview-passing = checks passed
msg-pr-overview-running = {$checks ->
        [one] 1 check running
        *[other] {$checks} checks running
    }
msg-pr-overview-failing = {$checks ->
        [one] 1 check failed
        *[other] {$checks} checks failed
    }
msg-pr-overview-approved = {$reviews} approved
msg-pr-overview-changes = {$reviews ->
        [one] 1 wants changes
        *[other] {$reviews} want changes
    }
msg-pr-overview-asked = {$reviews ->
        [one] waits for 1 review
        *[other] waits for {$reviews} reviews
    }
msg-pr-overview-not_mergeable = can't be merged

## dashboard
own-help-cmd-dashboard = Show what waits for you in all repositories: reviews, your pull requests, failing checks, issues
own-help-dashboard-owner = Only the repositories of this user or organisation
msg-dashboard-reviews = Waiting for your review
msg-dashboard-failing = Failing on the main branch
msg-dashboard-pulls = Your pull requests
msg-dashboard-issues = Issues assigned to you
msg-dashboard-more = … and {$count} more
msg-dashboard-due = due {DATETIME($at, dateStyle: "medium")}
msg-dashboard-notifications = {$count ->
    [one] 1 new notification: see `fj notifications list`
   *[other] {$count} new notifications: see `fj notifications list`
}
msg-dashboard-refused = Left out: {$reason}
msg-dashboard-nothing = Nothing waits for you

## notifications
own-help-cmd-notifications = What happened in the issues, pull requests and repositories that you follow
own-help-cmd-notifications-list = List the new ones, and those that are pinned
own-help-cmd-notifications-count = Print how many are new
own-help-cmd-notifications-view = Show one, with the newest comment
own-help-cmd-notifications-browse = Open one in your browser, or the page with all of them
own-help-cmd-notifications-read = Mark as read
own-help-cmd-notifications-unread = Mark as new again
own-help-cmd-notifications-pin = Pin: it stays in the list until it's marked as read
own-help-notifications-id = The number before the title in the list
own-help-notifications-ids = The numbers before the titles in the list
own-help-notifications-browse-id = The number before the title in the list; without it, the page with all of them opens
own-help-notifications-repo = Only those of this repository, as [HOST/]OWNER/NAME
own-help-notifications-list-all = Also those that were read
own-help-notifications-list-type = Only those about this
own-help-notifications-read-all = All that are new. What is pinned stays pinned
msg-notifications-none = No notifications
msg-notifications-none_new = No new notifications
msg-notifications-which = Which ones? Give their numbers, or --all
msg-notifications-kind = {$kind ->
    [Issue] issue
    [Pull] pull request
    [Commit] commit
   *[other] repository
}
msg-notifications-is_read = read
msg-notifications-is_pinned = pinned
msg-notifications-at = {DATETIME($at, dateStyle: "medium", timeStyle: "short")}
msg-notifications-read = Marked {$id} as read: {$title}
msg-notifications-unread = Marked {$id} as new: {$title}
msg-notifications-pinned = Pinned {$id}: {$title}
msg-notifications-read_all = {$count ->
    [0] Nothing was new
    [one] Marked 1 notification as read
   *[other] Marked {$count} notifications as read
}

## what fj issue lacks
own-help-issue-any = The issue or pull request, as [[HOST/]OWNER/NAME]#NUMBER
own-help-issue-comment-idx = A comment instead: its place in `issue view ISSUE comments`, from 0
own-help-yes = Don't ask first
own-help-cmd-issue-delete = Delete an issue, a pull request or a comment, for good
own-help-cmd-issue-pin = Pin an issue to the top of the repository's list
own-help-cmd-issue-unpin = Take a pinned issue down
own-help-issue-pin-position = At which place, from 1. One that is pinned already moves there
own-help-cmd-issue-pinned = Show the pinned issues, in their order
own-help-cmd-issue-lock = Let only those who may write to the repository comment (Forgejo 17 or later)
own-help-issue-lock-reason = Why, for everybody to read: Spam, Off-topic, Too heated, Resolved, or your own words
own-help-cmd-issue-unlock = Let everybody comment again (Forgejo 17 or later)
own-help-cmd-issue-attach = Attach files to an issue or comment
own-help-issue-attach-files = The files
own-help-cmd-issue-attachments = Look after the files that are attached to an issue or comment
own-help-cmd-issue-attachments-list = Show the attached files
own-help-cmd-issue-attachments-rename = Give an attached file another name
own-help-cmd-issue-attachments-delete = Delete an attached file, for good
own-help-issue-attachments-name = The name of the file, or its id when several have the same name
own-help-issue-attachments-new_name = Its new name
own-help-cmd-issue-react = Add a reaction, and show who reacted how
own-help-issue-react-reaction = +1, -1, laugh, hooray, confused, heart, rocket or eyes, or the emoji itself. Without it, only show them. Put `--` before -1
own-help-issue-react-rm = Take yours back
own-help-cmd-issue-due = Show or set the day when it should be done
own-help-issue-due-date = The day, as YYYY-MM-DD. Without it, show the one that is set
own-help-cmd-issue-label = Change the labels of several issues at once
own-help-issue-label-issues = The issues and pull requests, each as [[HOST/]OWNER/NAME]#NUMBER
own-help-cmd-issue-subscribe = Get notifications about an issue
own-help-cmd-issue-unsubscribe = Get no more notifications about an issue
own-help-issue-subscribe-user = Somebody else instead of you, which only an administrator of the server may
own-help-cmd-issue-subscribers = Show who subscribed to an issue. Whoever took part in it, or watches the repository, gets notifications too
own-help-cmd-issue-timeline = Show everything that happened to an issue
own-help-cmd-issue-time = Keep track of the time that issues take
own-help-cmd-issue-time-list = Show the time spent on an issue
own-help-cmd-issue-time-add = Add time spent on an issue
own-help-issue-time-duration = How long, for example 1h30m, 45m or 2d
own-help-cmd-issue-time-delete = Delete an entry
own-help-issue-time-id = The number before the entry in `issue time list`
own-help-cmd-issue-time-start = Start the stopwatch
own-help-cmd-issue-time-stop = Stop the stopwatch, and add the time to the issue
own-help-cmd-issue-time-cancel = Stop the stopwatch, and forget the time
own-help-cmd-issue-time-running = Show the stopwatches that are running
own-help-issue-search-everywhere = In all repositories that you can see
own-help-issue-search-unassigned = Only those that nobody is assigned to
own-help-issue-search-unblocked = Only those that no open issue blocks (see `issue depend`)
msg-bad_date = this isn't a day, as in 2027-01-31
msg-issue-labelled = Changed the labels of {$issue}
msg-issue-delete-confirm = Delete {$issue}, "{$title}", with all of its comments? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-issue-delete-confirm_comment = Delete comment {$comment} of {$issue}? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-issue-delete-cancelled = Not deleted. With --yes it isn't asked for
msg-issue-delete-success = Deleted {$issue}
msg-issue-delete-comment_success = Deleted comment {$comment} of {$issue}
msg-issue-pinned = Pinned {$issue}
msg-issue-unpinned = {$issue} isn't pinned any more
msg-issue-pinned_at = Pinned {$issue} at place {$position}
msg-issue-pin-places = There are only places 1 to {$last}
msg-issue-pinned-none = No pinned issues
msg-issue-locked = Locked {$issue}
msg-issue-unlocked = Unlocked {$issue}
msg-issue-lock-already = {$issue} was locked already
msg-issue-lock-not = {$issue} wasn't locked
msg-issue-lock-unknown = This Forgejo can't lock issues through its API: that needs version 17 or later
msg-issue-attached = Attached {$name}: {$url}
msg-issue-attachments-none = No files are attached
msg-issue-attachments-no_such = No attached file is called {$name}
msg-issue-attachments-several = Several attached files are called {$name}. Take the id of one: {$ids}
msg-issue-attachments-renamed = {$old} is called {$name} now
msg-issue-attachments-deleted = Deleted {$name}
msg-issue-reactions-none = No reactions to {$issue}
msg-issue-due = {$issue} is due {DATETIME($at, dateStyle: "medium")}
msg-issue-due-none = {$issue} has no due date
msg-issue-due-set = {$issue} is due {DATETIME($at, dateStyle: "medium")} now
msg-issue-due-unset = {$issue} has no due date any more
msg-issue-subscribed = You get notifications about {$issue} now
msg-issue-unsubscribed = You get no more notifications about {$issue}
msg-issue-subscribed_user = {$user} gets notifications about {$issue} now
msg-issue-unsubscribed_user = {$user} gets no more notifications about {$issue}
msg-issue-subscribers-none = Nobody subscribed to {$issue}
msg-issue-search-none = No issues
msg-issue-time-none = No time spent on {$issue} yet
msg-issue-time-none_running = No stopwatch is running
msg-issue-time-total = {$time} in all
msg-issue-time-added = Added {$time} to {$issue}
msg-issue-time-deleted = Deleted entry {$id} of {$issue}
msg-issue-time-started = The stopwatch of {$issue} is running
msg-issue-time-stopped = Stopped the stopwatch and added the time to {$issue}
msg-issue-time-cancelled = Stopped the stopwatch of {$issue} without adding the time
msg-issue-time-bad_duration = {$text} isn't a length of time. Write it like 1h30m, 45m or 2d
msg-issue-timeline-none = Nothing happened yet
msg-issue-timeline-title = changed the title from "{$old}" to "{$new}"
msg-issue-timeline-label = added the label {$label}
msg-issue-timeline-unlabel = removed the label {$label}
msg-issue-timeline-milestone = put it into the milestone {$milestone}
msg-issue-timeline-no_milestone = took it out of the milestone {$milestone}
msg-issue-timeline-assign = assigned {$user}
msg-issue-timeline-unassign = unassigned {$user}
msg-issue-timeline-did = {$type ->
    [comment] commented
    [close] closed it
    [reopen] opened it again
    [issue_ref] mentioned it in
    [pull_ref] mentioned it in
    [comment_ref] mentioned it in a comment on
    [commit_ref] mentioned it in the commit
    [start_tracking] started the stopwatch
    [stop_tracking] worked on it
    [cancel_tracking] cancelled the stopwatch
    [add_time_manual] added time
    [delete_time_manual] deleted time
    [added_deadline] set the due date
    [modified_deadline] changed the due date
    [removed_deadline] removed the due date
    [add_dependency] made it depend on
    [remove_dependency] made it no longer depend on
    [review] reviewed it
    [code] commented on the code
    [review_request] asked for a review
    [dismiss_review] dismissed a review
    [lock] locked it
    [unlock] unlocked it
    [pin] pinned it
    [unpin] unpinned it
    [change_target_branch] changed the base branch
    [delete_branch] deleted the branch
    [change_issue_ref] changed the branch it belongs to
    [merge_pull] merged it
    [pull_push] pushed commits
    [pull_scheduled_merge] scheduled the merge
    [pull_cancel_scheduled_merge] cancelled the scheduled merge
   *[other] {$type}
}

## branches, and what fj repo lacks
own-help-branch-name = The name of the branch
own-help-branch-rule = The branch, or a pattern such as release/*
own-help-cmd-branch-list = List the branches
own-help-branch-from = The branch, tag or commit to begin at. Without it, the main branch
own-help-cmd-branch-create = Create a branch on the server
own-help-cmd-branch-delete = Delete a branch on the server
own-help-branch-new_name = Its new name
own-help-cmd-branch-rename = Rename a branch on the server
own-help-cmd-branch-protections = Show how the branches are protected
own-help-branch-approvals = How many must approve a pull request
own-help-branch-check = A check that must pass, by its name. Can be given several times
own-help-branch-push = Those who may write to the repository may push to it, too
own-help-branch-push_user = Only this user may push. Can be given several times
own-help-branch-merge_user = Only this user may merge. Can be given several times
own-help-branch-signed = Commits must be signed
own-help-branch-block_rejected = A review that asks for changes stops the merge
own-help-branch-dismiss_stale = New commits take the approvals away
own-help-branch-up_to_date = The pull request must have everything of the branch
own-help-branch-admins = The rules are for administrators, too
own-help-cmd-branch-protect = Protect a branch, or change how it is protected
own-help-cmd-branch-unprotect = Take the protection away
own-help-cmd-branch = Branches on the server, and their protection
own-help-tag-pattern = For example v*
own-help-tag-user = A user who may. Can be given several times
own-help-tag-team = A team that may. Can be given several times
own-help-cmd-tag-protect = Let only some people make tags that fit a pattern
own-help-cmd-tag-protections = Show which tags are protected
own-help-tag-id = The number before the pattern in `tag protections`
own-help-cmd-tag-unprotect = Take a protection away
own-help-repo-collaborators-users = The users
own-help-cmd-repo-collaborators-list = List them, and what they may do
own-help-repo-collaborators-permission = What they may do
own-help-cmd-repo-collaborators-add = Give somebody access, or change what they may do
own-help-cmd-repo-collaborators-remove = Take their access away
own-help-cmd-repo-collaborators = Who may work on the repository
own-help-repo-teams-teams = The names of the teams
own-help-cmd-repo-teams-list = List them
own-help-cmd-repo-teams-add = Give teams access
own-help-cmd-repo-teams-remove = Take their access away
own-help-cmd-repo-teams = Which teams of the organisation may work on the repository
own-help-cmd-repo-keys-list = List them
own-help-repo-keys-title = What it is for
own-help-repo-keys-file = The file with the public key, or - for standard input
own-help-repo-keys-write = It may push, too
own-help-cmd-repo-keys-add = Add one
own-help-repo-keys-id = The number before the key in the list
own-help-cmd-repo-keys-delete = Delete one
own-help-cmd-repo-keys = Deploy keys: SSH keys for this repository only
own-help-repo-hooks-id = The number before the webhook in the list
own-help-cmd-repo-hooks-list = List them
own-help-repo-hooks-url = Where it goes
own-help-repo-hooks-event = What it is told, such as push, create, issues, pull_request or release. Can be given several times. Without it, push
own-help-repo-hooks-type = What the other side understands
own-help-repo-hooks-secret = What Forgejo signs the messages with
own-help-repo-hooks-authorization = The Authorization header to send
own-help-repo-hooks-branch = Only for branches that fit this pattern
own-help-repo-hooks-form = Send a form instead of JSON
own-help-cmd-repo-hooks-add = Add one
own-help-cmd-repo-hooks-delete = Delete one
own-help-cmd-repo-hooks-test = Send it a test message
own-help-cmd-repo-hooks = Webhooks: addresses that Forgejo tells what happens
own-help-repo-topics-topics = The topics
own-help-cmd-repo-topics-list = List them
own-help-cmd-repo-topics-add = Add some
own-help-cmd-repo-topics-remove = Take some away
own-help-cmd-repo-topics = Topics: words by which the repository is found
own-help-cmd-repo-mirrors-list = List the repositories that this one is pushed to
own-help-repo-mirrors-url = The address of the other repository
own-help-repo-mirrors-interval = How often, for example 8h0m0s
own-help-repo-mirrors-on_commit = Also whenever something is pushed here
own-help-repo-mirrors-branch = Only branches that fit this pattern
own-help-repo-mirrors-user = The user name there
own-help-repo-mirrors-password_file = The file with the password or token there, or - for standard input
own-help-repo-mirrors-ssh = Use SSH, with a key that is shown then
own-help-cmd-repo-mirrors-add = Push this repository to another one from now on
own-help-repo-mirrors-name = Its name in the list
own-help-cmd-repo-mirrors-delete = Stop pushing to one
own-help-cmd-repo-mirrors-sync = Push to all of them now
own-help-cmd-repo-mirrors-pull = Get what is new, when this repository is a copy of another one itself
own-help-cmd-repo-mirrors = Copies of the repository on other servers
own-help-repo-branch = The branch. Without it, the main one
own-help-cmd-repo-sync = Bring what is new in the original into a fork
own-help-repo-new_owner = The user or organisation that gets it
own-help-cmd-repo-transfer = Give the repository to somebody else
own-help-cmd-repo-accept-transfer = Take a repository that somebody wants to give you
own-help-cmd-repo-reject-transfer = Refuse a repository that somebody wants to give you
own-help-repo-template = The template, as [HOST/]OWNER/NAME
own-help-repo-new = The new repository, as [OWNER/]NAME
own-help-cmd-repo-generate = Make a new repository from a template
own-help-repo-commits_from = The branch, tag or commit to begin at
own-help-repo-commits_path = Only those that changed this file or folder
own-help-cmd-repo-commits = List commits, the newest first
own-help-repo-path = The file or folder. Without it, the topmost folder
own-help-repo-ref = The branch, tag or commit. Without it, the main branch
own-help-cmd-repo-files = Print a file, or list a folder
own-help-cmd-repo-stargazers = List who starred the repository
own-help-cmd-repo-forks = List the forks of the repository
msg-not_confirmed = Nothing was changed. With --yes it isn't asked for
msg-branch-none = No branches
msg-branch-protected = protected
msg-branch-created = Created the branch {$branch}
msg-branch-deleted = Deleted the branch {$branch}
msg-branch-renamed = Renamed the branch {$branch} to {$name}
msg-branch-no_such = There is no branch {$branch}
msg-branch-protections-none = No branch is protected
msg-branch-protect-done = {$branch} is protected:
msg-branch-unprotected = {$branch} isn't protected any more
msg-branch-rule-all_checks = all checks must pass
msg-branch-rule-checks = these checks must pass: {$checks}
msg-branch-rule-no_push = only by pull request
msg-branch-rule-push = whoever may write may push
msg-branch-rule-push_by = may push: {$names}
msg-branch-rule-merge_by = may merge: {$names}
msg-branch-rule-signed = signed commits only
msg-branch-rule-rejected = a review that asks for changes stops it
msg-branch-rule-stale = new commits take approvals away
msg-branch-rule-outdated = pull requests must be up to date
msg-branch-rule-admins = for administrators, too
msg-tag-protections-none = No tags are protected
msg-tag-protect-who = Who may make them? Name them with --user or --team
msg-tag-protect-done = Tags like {$pattern} are protected:
msg-tag-protect-nobody = nobody may make them
msg-tag-protect-only = only {$names}
msg-tag-unprotected = Took away protection {$id}
msg-collaborators-none = No collaborators
msg-collaborators-added = {$user} has {$permission} access to {$repo} now
msg-collaborators-removed = {$name} has no access to {$repo} any more
msg-repo-teams-none = No teams
msg-repo-teams-added = The team {$name} works on {$repo} now
msg-repo-teams-removed = The team {$name} doesn't work on {$repo} any more
msg-deploy-keys-none = No deploy keys
msg-deploy-keys-read = may read
msg-deploy-keys-write = may read and write
msg-deploy-keys-deleted = Deleted deploy key {$id}
msg-hooks-none = No webhooks
msg-hooks-off = switched off
msg-hooks-deleted = Deleted webhook {$id}
msg-hooks-tested = Sent a test message to webhook {$id}
msg-hooks-unknown_event = Forgejo doesn't know the event {$event}
msg-topics-none = No topics
msg-topics-added = Added the topic {$name} to {$repo}
msg-topics-removed = Took the topic {$name} from {$repo}
msg-mirrors-none = It isn't pushed anywhere
msg-mirrors-on_commit = and whenever something is pushed
msg-mirrors-deleted = Stopped pushing to {$name}
msg-mirrors-syncing = Forgejo is pushing to all of them now
msg-mirrors-pulling = Forgejo is getting what is new
msg-sync-nothing = {$branch} has everything of the original already
msg-sync-diverged = {$branch} has commits of its own, so Forgejo can't sync it. Merge the original with git
msg-transfer-done = {$repo} belongs to {$owner} now
msg-transfer-asked = Asked {$owner} to take {$repo}
msg-transfer-accepted = You have {$repo} now
msg-transfer-rejected = Refused {$repo}
msg-generate-done = Created {$repo}: {$url}
msg-commits-none = No commits
msg-files-none = Nothing in there
msg-stargazers-none = Nobody starred it yet
msg-forks-none = No forks
msg-branch-delete-confirm = Delete the branch {$branch} of {$repo}? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-transfer-confirm = Give {$repo} to {$owner}? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-branch-rule-approvals = {$count ->
    [one] needs 1 approval
   *[other] needs {$count} approvals
}
msg-sync-done = {$count ->
    [one] Brought 1 commit into {$branch}
   *[other] Brought {$count} commits into {$branch}
}

## runners, checks, and what fj release lacks
own-help-actions-scope-org = Those of this organisation instead
own-help-actions-scope-mine = Your own, for all of your repositories
own-help-cmd-actions-runners-list = List them
own-help-actions-runners-all = Also those of the organisation and of the whole forge that work for it
own-help-cmd-actions-runners-jobs = List the jobs that wait for a runner, with the reason, and those that run
own-help-actions-runners-labels = Only jobs that a runner with these labels could do, such as docker,arm64
own-help-actions-runners-name = Its name
own-help-actions-runners-description = What it is for
own-help-actions-runners-ephemeral = It does one job only, and is gone then
own-help-cmd-actions-runners-add = Make a new one, and print what it needs to sign in
own-help-actions-runners-id = The number before its name in the list
own-help-cmd-actions-runners-delete = Delete one
own-help-cmd-actions-runners = Runners: the programs that do the jobs of Actions
own-help-release-more-release = The name of the release. Without it, the latest
own-help-cmd-release-latest = Show the latest release that is neither a draft nor a prerelease
own-help-release-more-pattern = Only files whose names fit, with * and ?, such as *.tar.gz. Can be given several times
own-help-release-more-dir = The folder to put them in
own-help-release-more-force = Replace files that are there already
own-help-cmd-release-download = Download the attached files of a release, all or some
own-help-release-more-replace_name = The name of the release
own-help-release-more-files = The files
own-help-cmd-release-replace = Attach files to a release, in place of those with the same names
own-help-release-more-new_name = Its new name
own-help-cmd-release-asset-rename = Give an attached file another name
own-help-repo-checks-ref = The branch, tag or commit. Without it, the main branch
own-help-cmd-repo-checks = Show the checks of a commit
own-help-repo-checks-set_ref = The branch, tag or commit
own-help-repo-checks-context = The name of the check
own-help-repo-checks-state = How it went
own-help-repo-checks-description = A few words about it
own-help-repo-checks-url = Where to read more
own-help-cmd-repo-set-check = Report a check of your own for a commit
msg-runners-none = No runners
msg-runners-no_jobs = No jobs wait or run
msg-runners-added = Made the runner {$name}. Put these into its configuration; the token isn't shown again:
msg-runners-deleted = Deleted runner {$id}
msg-release-download-none = This release has no files like that
msg-release-download-exists = {$file} is there already. Use --force to replace it
msg-release-replaced = Replaced {$name}
msg-release-attached = Attached {$name}
msg-release-renamed = Renamed {$old} to {$name}
msg-checks-none = No checks
msg-checks-set = Reported {$context} for {$commit}
msg-runners-state = {$state ->
    [offline] offline
    [idle] idle
    [active] at work
   *[other] {$state}
}
msg-runners-job = {$state ->
    [running] running
    [none] no runner fits
    [offline] its runners are offline
    [active] its runners are at work
    [idle] a runner is free
    [waiting] waiting
   *[other] {$state}
}

## packages, and what fj wiki, org and user lack
own-help-wiki-body = What it says, as Markdown. Without it, your editor opens
own-help-wiki-body_file = A file with it, or - for standard input
own-help-wiki-message = The message of the commit
own-help-wiki-title = Its title
own-help-cmd-wiki-create = Create a page
own-help-wiki-new_title = Its new title. By itself, only that changes
own-help-cmd-wiki-edit = Change a page, or its title
own-help-cmd-wiki-delete = Delete a page
own-help-cmd-wiki-revisions = List the changes of a page
own-help-org-more-org = The organisation
own-help-org-more-file = The picture: PNG, JPEG, GIF or WebP
own-help-org-more-new_name = Its new name
own-help-cmd-org-rename = Give the organisation another name
own-help-cmd-org-delete = Delete the organisation. It must have no repositories
own-help-org-more-user = The user
own-help-cmd-org-remove-member = Take somebody out of all teams of the organisation
own-help-cmd-org-avatar = Set or remove the picture of the organisation
own-help-cmd-user-blocked = List whom you have blocked
own-help-cmd-org-block = Block a user from an organisation
own-help-cmd-org-unblock = Unblock a user
own-help-cmd-org-blocked = List whom an organisation has blocked
own-help-cmd-user-avatar = Set or remove your picture
own-help-package-type = Its type, such as generic, container, npm or debian
own-help-package-name = Its name
own-help-package-version = The version
own-help-package-owner = The user or organisation it belongs to. Without it, you
own-help-package-query = Only names with this in them
own-help-package-of_type = Only of this type
own-help-cmd-package-list = List them
own-help-cmd-package-view = Show a version and its files
own-help-cmd-package-delete = Delete a version
own-help-package-repo_name = The name of the repository
own-help-cmd-package-link = Show it on the page of a repository of the same owner
own-help-cmd-package-unlink = Take it off the page of its repository
own-help-cmd-package = Packages: what is published in the registries of the forge
msg-wiki-created = Created the page {$page}
msg-wiki-edited = Changed the page {$page}
msg-wiki-deleted = Deleted the page {$page}
msg-wiki-no_page = The wiki has no page {$page}
msg-org-deleted = Deleted {$org}
msg-org-renamed = Renamed {$org} to {$name}
msg-org-member-removed = {$user} isn't a member of {$org} any more
msg-avatar-set = Changed the picture
msg-avatar-unset = Removed the picture
msg-avatar-which = Which picture? Give a file, or --unset
msg-user-blocked-none = You haven't blocked anybody
msg-org-blocked-none = {$org} hasn't blocked anybody
msg-package-none = {$owner} has no packages like that
msg-package-deleted = Deleted {$package} {$version}
msg-package-linked = {$package} is on the page of {$repo} now
msg-package-unlinked = {$package} isn't on the page of a repository any more
msg-wiki-delete-confirm = Delete the page {$page}? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-org-delete-confirm = Delete the organisation {$org}, for good? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-package-delete-confirm = Delete {$package} {$version}? (y/N)
    .yes =
        Yes
        yes
        Y
        y

## fjerb admin
own-help-admin-user = The name of the user
own-help-admin-new_name = Its new name
own-help-admin-email = The address for mail
own-help-admin-full_name = The full name
own-help-cmd-admin-users-list = List them, 50 at a time
own-help-admin-password_stdin = Read the password from standard input
own-help-admin-keep_password = The random password needn't be changed at the first sign-in
own-help-admin-admin = Make it an administrator
own-help-admin-restricted = It sees only what it is a member of
own-help-admin-notify = Send a mail that says so
own-help-cmd-admin-users-create = Make an account. Without --password-stdin its password is random, printed, and to be changed at the first sign-in
own-help-admin-new_password = Give it a new random password, print it, and have it changed at the next sign-in
own-help-admin-no_admin = Make it an administrator no longer
own-help-admin-lock = Don't let it sign in
own-help-admin-unlock = Let it sign in again
own-help-admin-unrestricted = Take away that restriction
own-help-cmd-admin-users-edit = Change an account
own-help-cmd-admin-users-rename = Give an account another name
own-help-admin-purge = With its repositories, organisations and comments
own-help-cmd-admin-users-delete = Delete an account
own-help-admin-token_name = The name of the token
own-help-cmd-admin-tokens-list = List them. What they are isn't shown
own-help-admin-scope = What it may do, such as read:repository or write:issue; all is everything. Can be given several times
own-help-cmd-admin-tokens-create = Make one, and print it. It isn't shown again
own-help-cmd-admin-tokens-delete = Delete one
own-help-admin-id = The number before its name in the list
own-help-cmd-admin-runners-list = List them
own-help-admin-runners-all = Also those of repositories, organisations and users
own-help-admin-runner_name = Its name
own-help-admin-description = What it is for
own-help-admin-ephemeral = It does one job only, and is gone then
own-help-cmd-admin-runners-add = Make a new one, and print what it needs to sign in
own-help-cmd-admin-runners-delete = Delete one
own-help-cmd-admin-cron-list = List them, and when they run
own-help-admin-task = Its name
own-help-cmd-admin-cron-run = Start one now
own-help-admin-name = Owner and name, such as drew/old
own-help-admin-query = Only those that fit, such as drew/*
own-help-cmd-admin-unadopted-list = List them
own-help-cmd-admin-unadopted-adopt = Make a repository of one
own-help-cmd-admin-unadopted-delete = Delete the files of one
own-help-cmd-admin-users = The accounts
own-help-cmd-admin-tokens = Access tokens of an account
own-help-cmd-admin-orgs = List all organisations
own-help-admin-email_query = A part of the address or name
own-help-cmd-admin-emails = List all addresses for mail, or find whose one is
own-help-cmd-admin-runners = The runners of Actions for the whole forge
own-help-cmd-admin-cron = The tasks that Forgejo does by the clock
own-help-cmd-admin-unadopted = Folders on the server that are no repository yet
own-help-cmd-admin = For administrators: accounts, tokens, runners and tasks of the whole forge
msg-admin-never = never
msg-admin-users-none = No accounts here
msg-admin-user-admin = administrator
msg-admin-user-locked = locked
msg-admin-user-inactive = not activated
msg-admin-user-restricted = restricted
msg-admin-user-last_login = last here {$when}
msg-admin-user-created = Made the account {$user}
msg-admin-user-edited = Changed the account {$user}
msg-admin-user-password = Its password: {$password}
msg-admin-user-nothing = Nothing to change: give at least one option
msg-admin-tokens-none = {$user} has no access tokens
msg-admin-token-created = Made the token {$name} of {$user}. It isn't shown again:
msg-admin-token-deleted = Deleted the token {$name} of {$user}
msg-admin-orgs-none = No organisations here
msg-admin-emails-none = No addresses like that
msg-admin-cron-times = last {$last}, next {$next}
msg-admin-cron-started = Started {$task}
msg-admin-unadopted-none = No such folders
msg-admin-unadopted-adopted = {$repo} is a repository now
msg-admin-unadopted-name = {$name} isn't an owner and a name, such as drew/old
msg-admin-email-second = {", not the main one"}
msg-admin-email-unverified = {", not verified"}
msg-admin-user-delete-confirm = Delete the account {$user}? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-admin-user-purge-confirm = Delete the account {$user} with its repositories, organisations and comments, for good? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-admin-token-delete-confirm = Delete the token {$name} of {$user}? (y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-admin-unadopted-delete-confirm = Delete the files of {$repo} on the server, for good? (y/N)
    .yes =
        Yes
        yes
        Y
        y

## settings and accounts
own-help-setup-add = Keep who is signed in there already, as another account
own-help-setup-no_browser = Print the address for a browser elsewhere, and ask where it ended up
own-help-setup-account = Only this account of several
own-help-cmd-auth-accounts = List the accounts you are signed in with. * marks the one in use
own-help-setup-switch_name = Its name. Without it, the other one of two
own-help-cmd-auth-switch = Use another account of a server
own-help-setup-user = Your name there
own-help-setup-scope = What it may do, such as read:repository or write:issue. Can be given several times. Without it, everything
own-help-setup-token_name = The name of the token
own-help-setup-otp = The code of your second factor. It is asked for when needed
own-help-setup-password_stdin2 = Read the password from standard input
own-help-setup-print = Print the token instead of signing in with it
own-help-cmd-auth-create-token = Sign in with your password: it makes an access token, and keeps only that
own-help-setup-action = What git wants
own-help-cmd-auth-git-credential = For git: says name and password for a server you are signed in to
own-help-cmd-auth-setup-git = Let git use your sign-ins for https addresses. For all servers, or the one of --host
own-help-setup-name = host, remote, account or token-command
own-help-setup-global = For all repositories, not only this one
own-help-cmd-config-list = List what is set
own-help-cmd-config-get = Print a setting
own-help-setup-value = Its value
own-help-cmd-config-set = Change a setting. With --host, for that server only
own-help-cmd-config-unset = Remove a setting
own-help-cmd-config = Settings, for you or for one repository. They are in git's settings, under fjerb
msg-account-unknown = You aren't signed in as {$name} at {$host}. See `fj auth accounts`, and `fj auth login --add`
msg-account-in_use = {$name} is in use at {$host} now
msg-account-still = {$name} stays signed in. `fj auth switch {$name}` goes back
msg-account-signed_out = Signed {$name} out of {$host}
msg-account-nameless = (can't ask who: the token isn't good any more, or the server doesn't answer)
msg-account-only_one = There is no other account at {$host}. `fj auth login --add` adds one
msg-account-which = Which one? {$names}
msg-token-no_host = FJERB_TOKEN is set, but not for which server. Set FJERB_HOST too, such as git.example.com
msg-token-command_failed = The token-command for {$host} gave no token. See `fj config list`
msg-token-already = You are signed in at {$host} already. Use --add for another account
msg-token-made = Made the access token {$name}
msg-token-signed_in = Signed in at {$host}
msg-login-elsewhere = Open this in any browser and allow it. The page it ends up on won't load; copy its address, which begins with http://127.0.0.1:26218/
msg-git-set_up = git uses your sign-in at {$host} now
msg-config-none = Nothing is set
msg-config-unknown = There is no setting {$name}, only {$names}
msg-config-no_repo = There is no repository here. Use --global to set it for all of them
msg-config-bad_host = {$value} isn't the name of a server, such as git.example.com
msg-config-empty = The value is empty. To remove a setting, use `fj config unset`
msg-config-host_for_host = The host can't be set for a host: leave out --host
msg-config-only_here = {$name} can only be set for one repository
msg-config-only_global = {$name} can only be set with --global
msg-config-needs_host = Say for which server, with --host
msg-config-not_set = {$name} isn't set there
msg-token-password = Password of {$user} at {$host}:{" "}
msg-token-otp = Code of your second factor:{" "}
msg-login-came_back = Its address:{" "}
msg-config-here = {" "}(this repository)

## files on the server, quotas, times
own-help-more-path = The path of the file in the repository
own-help-more-branch = The branch. Without it, the main one
own-help-more-new_branch = Put the commit on a new branch with this name
own-help-more-message = The message of the commit
own-help-more-since = From this day on, such as 2026-12-31
own-help-more-before = Before this day
own-help-more-from = A file with the content, or - for standard input. Without it, your editor opens
own-help-cmd-repo-write-file = Add or change a file, without a clone
own-help-cmd-repo-delete-file = Delete a file, without a clone
own-help-more-user = Only that of this user
own-help-cmd-repo-times = List the time spent on all issues and pull requests
own-help-more-hook_url = The new address
own-help-more-hook_events = What it is told from now on, instead of the events that it has. Can be given several times
own-help-more-on = Switch it on
own-help-more-off = Switch it off
own-help-cmd-repo-hooks-edit = Change a webhook. What you leave out stays
own-help-more-wait = Wait until the run has finished, and show it. Fails when the run did
own-help-more-files = List what takes up space, the largest first
own-help-more-org = The organisation
own-help-cmd-org-quota = Show how much space is used, and the limits
own-help-cmd-user-quota = Show how much space you use, and the limits
own-help-cmd-org-hooks = Webhooks for all repositories of an organisation
own-help-cmd-user-hooks = Webhooks for all your repositories
msg-repo-file-added = Added {$path} in commit {$commit}
msg-repo-file-changed = Changed {$path} in commit {$commit}
msg-repo-file-deleted = Deleted {$path} in commit {$commit}
msg-repo-file-unchanged = {$path} is like that already
msg-repo-file-none = There is no file {$path}
msg-repo-file-not_a_file = {$path} isn't a file
msg-repo-file-binary = {$path} isn't text. Give the new content with --from
msg-repo-times-none = No time was recorded
msg-hooks-not_taken = The server left out: {$event}
msg-runs-not_told = The workflow was started, but this server doesn't say as which run. See `fj actions runs list`
msg-quota-none = This server has no quotas
msg-quota-no_files = Nothing there
msg-quota-no_limit = The server names no limit. It may still have one
msg-quota-repos = Repositories:
msg-quota-lfs = LFS:
msg-quota-releases = Files of releases:
msg-quota-issues = Files of issues:
msg-quota-artifacts = Artifacts:
msg-quota-packages = Packages:
msg-quota-all = Together:
msg-quota-limit = Limit for {$what}:
msg-quota-of = {$used} of {$limit}
msg-quota-unlimited = none
msg-quota-full = full
own-help-cmd-admin-hooks = Webhooks for all repositories of the forge
own-help-admin-new_repos = Not for all repositories: every one that is made from now on gets its own copy. Forgejo doesn't list such a webhook, so keep its number
own-help-cmd-user-apps = Your OAuth applications: programs that people sign in to with their account here
own-help-cmd-user-apps-list = List them. Their secrets aren't shown
own-help-cmd-user-apps-add = Add one, and print its id and its secret. The secret isn't shown again
own-help-cmd-user-apps-edit = Change one. What you leave out stays, but it gets a new secret, and the old one stops working
own-help-cmd-user-apps-delete = Delete one. Whoever signed in with it has to do without
own-help-apps-id = The number before the application in the list
own-help-apps-name = What people see when they are asked whether it may sign them in
own-help-apps-new_name = The new name
own-help-apps-redirect = Where Forgejo sends people back to. Can be given several times
own-help-apps-new_redirect = Where Forgejo sends people back to from now on, instead of the addresses that it has. Can be given several times
own-help-apps-public = It can't keep a secret, such as a program on people's own computers
own-help-apps-confidential = It can keep a secret, such as a server
own-help-apps-new_secret = Change nothing but the secret
msg-admin-hooks-not_listed = Forgejo doesn't list this webhook. Its number is needed to change or delete it
msg-apps-none = You have no OAuth applications
msg-apps-public = public
msg-apps-added = Added the application {$name}, number {$id}
msg-apps-edited = Changed the application {$name}, number {$id}
msg-apps-client_id = Client ID: {$id}
msg-apps-secret = Secret: {$secret}
msg-apps-once = The secret isn't shown again
msg-apps-edit-confirm = This gives {$name} a new secret, and the old one stops working. Go on? (y/N)
msg-apps-delete-confirm = Delete the application {$name}? (y/N)
own-help-cmd-admin-quota = How much space people and organisations may use
own-help-cmd-admin-quota-show = Show how much space somebody uses, and their limits
own-help-cmd-admin-quota-rules = Rules: a limit, and what counts towards it
own-help-cmd-admin-quota-rules-list = List them
own-help-cmd-admin-quota-rules-create = Make one. It counts for nobody until it is in a group
own-help-cmd-admin-quota-rules-edit = Change one, for everybody in a group that has it
own-help-cmd-admin-quota-rules-delete = Delete one, and take it out of every group
own-help-cmd-admin-quota-groups = Groups: rules, and the people and organisations they count for
own-help-cmd-admin-quota-groups-list = List them, with their rules
own-help-cmd-admin-quota-groups-create = Make one
own-help-cmd-admin-quota-groups-delete = Delete one. Its rules stay
own-help-cmd-admin-quota-groups-add-rule = Give a group another rule
own-help-cmd-admin-quota-groups-remove-rule = Take a rule out of a group
own-help-cmd-admin-quota-groups-users = List who is in a group
own-help-cmd-admin-quota-groups-add-user = Put a person or an organisation into a group. From then on only what a rule of their groups names is allowed
own-help-cmd-admin-quota-groups-remove-user = Take a person or an organisation out of a group. Without any group the server's own limit counts
own-help-admin-quota-user = The name of the person or the organisation
own-help-admin-quota-rule = The name of the rule
own-help-admin-quota-group = The name of the group
own-help-admin-quota-limit = How much is allowed, such as 500MB, 1.5GB, 2GiB, or unlimited. With 0 nothing is
own-help-admin-quota-for = What counts. Given several times, the sum of them all counts
own-help-admin-quota-new_for = What counts from now on, instead of what did. Given several times, the sum of them all counts
own-help-admin-quota-with_rule = A rule that it has, which must be there already. Can be given several times
msg-admin-quota-no_rules = There are no rules
msg-admin-quota-no_groups = There are no groups
msg-admin-quota-no_users = Nobody is in the group {$name}
msg-admin-quota-no_rule = There is no rule {$name}
msg-admin-quota-no_group = There is no group {$name}
msg-admin-quota-not_in = {$name} isn't in the group {$group}
msg-admin-quota-empty = no rules
msg-admin-quota-unlimited = no limit
msg-admin-quota-added = {$user} is in the group {$name} now
msg-admin-quota-removed = {$user} isn't in the group {$name} any more
msg-admin-quota-refused = No rule of {$user}'s groups names these, so Forgejo refuses them: {$what}
msg-admin-quota-size = {$size} isn't a size. Such as 500MB, 1.5GB, 2GiB or unlimited
msg-admin-quota-rule-confirm = Delete the rule {$name}, also from every group? (y/N)
msg-admin-quota-group-confirm = Delete the group {$name}? (y/N)
