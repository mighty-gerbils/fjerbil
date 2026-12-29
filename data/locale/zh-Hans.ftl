-dash =
    { IS_MINIMAL() ->
        [yes] -
       *[no] —
    }
msg-whoami = 当前已登录 { $name }@{ $host }
msg-auth-login-oauth_unsupported =
    您安装的 fj 不支持对 { $host_domain } 使用 `login`

    请访问 { $applications_url }
    创建令牌，并使用 `fj auth add-key` 登录
msg-auth-login-canceled = 登录已取消
msg-auth-login-browser_success = 已认证！请关闭此标签页并返回终端。
msg-auth-login-browser_failure = 认证失败。
msg-auth_logout-success = 已退出登录 { $host }
msg-auth_logout-already_signed_out = 尚未登录 { $host }
msg-auth-use_ssh-not_logged_in = 未登录 { $host }
msg-auth-use_ssh-enabled = 现在将默认对 { $host } 使用 SSH
msg-auth-use_ssh-disabled = 将不再默认对 { $host } 使用 SSH
msg-auth-use_ssh-already_enabled = 已默认对 { $host } 使用 SSH
msg-auth-use_ssh-already_disabled = 尚未默认对 { $host } 使用 SSH
msg-auth-add_token-prompt = 新密钥：
msg-auth-add_token-already_exists = { $host } 的密钥已存在
msg-auth-list-none = 无登录记录。
msg-actions-variable-create-already_exists = 变量已存在，请传递 --force 以替换它。
msg-actions-variable-create-already_exists_forced = 变量已存在，正在更新。
msg-actions-variable-delete-success = 变量 { $name } 已删除。
msg-actions-dispatch-success =
    已在 { $ref } 中调度工作流 { $name }，包含 { $n_inputs ->
        [one] 1 个输入
       *[other] { $n_inputs } 个输入
    }。
msg-org-list-no_results = 无结果。
msg-org-list-page_number = 第 { $page } 页，共 { $total } 页
msg-org-view-org_name =
    { OPT($full_name) ->
       *[none] { STYLE("bold", "bright-cyan") }{ $name }{ STYLE("reset") }
        [some] { STYLE("bold", "bright-cyan") }{ $full_name }{ STYLE("reset") } { STYLE("light-gray") }({ $name }){ STYLE("reset") }
    }
msg-org-view-visibility =
    { $visibility ->
        [public] 公开
        [limited] 受限
       *[private] 私有
    }
msg-org-view-member_count =
    { $member_count ->
        [one] { STYLE("bold") }1{ STYLE("reset") } 个成员
       *[other] { STYLE("bold") }{ $member_count }{ STYLE("reset") } 个成员
    }
msg-org-view-team_count =
    { $team_count ->
        [one] { STYLE("bold") }1{ STYLE("reset") } 个团队
       *[other] { STYLE("bold") }{ $team_count }{ STYLE("reset") } 个团队
    }
msg-org-create-invalid_character =
    组织名称只能包含字母数字字符、短横线、下划线或句点。
      如果您希望名称包含其他字符，请尝试设置 --full-name 标志
msg-org-create-invalid_starting_character =
    组织名称只能以字母数字字符开头。
      如果您希望名称以其他字符开头，请尝试设置 --full-name 标志
msg-org-create-invalid_ending_character =
    组织名称只能以字母数字字符结尾。
      如果您希望名称以其他字符结尾，请尝试设置 --full-name 标志
msg-org-create-invalid_consecutive_characters =
    组织名称不能包含连续的非字母数字字符。
      如果您希望在名称中包含此类字符，请尝试设置 --full-name 标志
msg-org-create-success =
    已创建新的{ $visibility ->
        [public] 公开
        [limited] 受限
       *[private] 私有
    }组织 { OPT($full_name) ->
       *[none] { STYLE("bold", "bright-cyan") }{ $name }{ STYLE("reset") }
        [some] { STYLE("bold", "bright-cyan") }{ $full_name }{ STYLE("reset") } { STYLE("light-gray") }({ $name }){ STYLE("reset") }
    }
msg-org-members-no_results = 无结果。
msg-org-members-page_number = 第 { $page } 页，共 { $total } 页
msg-org-members-entry =
    { OPT($full_name) ->
       *[none] { STYLE("bold", "bright-cyan") }{ $username }{ STYLE("reset") }
        [some] { STYLE("bold", "bright-cyan") }{ $full_name }{ STYLE("reset") } { STYLE("light-gray") }({ $username }){ STYLE("reset") }
    }
msg-org-visibility-public = 您是 { STYLE("bold", "bright-cyan") }{ $org_name }{ STYLE("reset") } 的公开成员
msg-org-visibility-private = 您是 { STYLE("bold", "bright-cyan") }{ $org_name }{ STYLE("reset") } 的私有成员
msg-org-visibility-set_public = 您现在已是 { STYLE("bold", "bright-cyan") }{ $org_name }{ STYLE("reset") } 的公开成员
msg-org-visibility-set_private = 您现在已是 { STYLE("bold", "bright-cyan") }{ $org_name }{ STYLE("reset") } 的私有成员
msg-org-visibility-not_member = 您不是 { STYLE("bold", "bright-cyan") }{ $org_name }{ STYLE("reset") } 的成员
msg-org-label-add-success = 已创建新标签 { $label }
msg-org-label-edit-success = 已将标签 { $old_label } 更改为 { $label }
msg-org-label-remove-success = 已移除标签 { $label }
msg-org-repo-list-no_results = 无结果。
msg-org-repo-list-page_number = 第 { $page } 页，共 { $total } 页
msg-org-team-view =
    { STYLE("bright-blue", "bold") }{ $name }{ STYLE("reset") } 在组织 { STYLE("bold") }{ $org }{ STYLE("reset") } 中 { $admin ->
        [yes] { -dash } { STYLE("bright-red") }管理员{ STYLE("reset") }
       *[no] { "" }
    }
msg-org-team-view-read_only = 只读：
msg-org-team-view-read_write = 读/写：
msg-org-team-view-perms-wiki = Wiki
msg-org-team-view-perms-ext_wiki = 外部 Wiki
msg-org-team-view-perms-issues = 议题
msg-org-team-view-perms-ext_issues = 外部议题
msg-org-team-view-perms-pulls = 合并请求
msg-org-team-view-perms-projects = 项目
msg-org-team-view-perms-actions = CI
msg-org-team-view-perms-code = 代码
msg-org-team-view-perms-releases = 版本发布
msg-org-team-view-perms-packages = 软件包
msg-org-team-create-success =
    已在组织 { STYLE("bold") }{ $org }{ STYLE("reset") } 中创建新的{ $admin ->
        [yes] 管理员
       *[no] { "" }
    }团队 { STYLE("bright-blue", "bold") }{ $name }{ STYLE("reset") }
msg-org-team-delete-confirmation = 您确定要删除 { STYLE("bold") }{ $org }/{ $name }{ STYLE("reset") } 吗？
    .yes =
        是
        是
        Y
        y
    .no =
        否
        否
        N
        n
msg-org-team-repo-list-no_results = 无结果。
msg-org-team-repo-list-page_number = 第 { $page } 页，共 { $total } 页
msg-org-team-repo-add-success = 已将 { STYLE("bold") }{ $org }/{ $repo }{ STYLE("reset") } 添加到团队 { STYLE("bold", "bright-blue") }{ $team }{ STYLE("reset") }
msg-org-team-repo-rm-success = 已将 { STYLE("bold") }{ $org }/{ $repo }{ STYLE("reset") } 从团队 { STYLE("bold", "bright-blue") }{ $team }{ STYLE("reset") } 中移除
msg-org-team-member-list-no_results = 无结果。
msg-org-team-member-list-page_number = 第 { $page } 页，共 { $total } 页
msg-org-team-member-add-success = 已将 { STYLE("bold", "bright-cyan") }{ $user }{ STYLE("reset") } 添加到团队 { STYLE("bold", "bright-blue") }{ $team }{ STYLE("reset") }
msg-org-team-member-rm-success = 已将 { STYLE("bold", "bright-cyan") }{ $user }{ STYLE("reset") } 从团队 { STYLE("bold", "bright-blue") }{ $team }{ STYLE("reset") } 中移除
msg-issue-create-no_templates = { $owner }/{ $repo } 没有任何议题模板
msg-issue-create-templates_required =
    { $owner }/{ $repo } 要求使用模板。
    请使用 `--template <NAME>` 选择一个。
msg-issue-create-templates_enabled =
    { $owner }/{ $repo } 使用议题模板。
    请使用 `--template <NAME>` 选择一个，
    或使用 `--no-template` 从头编写一个。
msg-issue-create-success = 已创建议题 #{ $number }：{ $title }
msg-issue-view-header =
    { STYLE("yellow") }{ $title } { STYLE("dark-grey") }#{ $number }{ STYLE("reset") }
    作者：{ STYLE("white") }{ $author }{ STYLE("reset") } { -dash } { $state ->
        [open] { STYLE("bright-green") }开启{ STYLE("reset") }
        [closed] { STYLE("bright-red") }已关闭{ STYLE("reset") }
       *[other] $state
    }
msg-issue-view-comment_count =
    { $comments ->
        [one] 1 条评论
       *[other] { $comments } 条评论
    }
msg-issue-search-entry = #{ $number }：{ $title }（作者：{ $author }）
msg-issue-templates-none = 没有议题模板或联系信息。
msg-issue-templates-blank_allowed = 允许使用“--no-template”
msg-issue-templates-blank_not_allowed = 不允许使用“--no-template”
msg-issue-view-comments-comment_header =
    { OPT($full_name) ->
       *[none] { STYLE("bold", "bright-cyan") }{ $username }{ STYLE("reset") } 说：
        [some] { STYLE("bold", "bright-cyan") }{ $full_name }{ STYLE("reset") } { STYLE("dark-gray") }({ $username }){ STYLE("reset") } 说：
    }
msg-issue-view-comments-attachments =
    { $attachments ->
        [one] 1 个附件
       *[other] { $attachments } 个附件
    }
msg-issue-edit-title-empty = 标题不能为空
msg-issue-edit-title-no_newlines = 标题不能包含换行符
msg-issue-assign-success =
    已将 { $added ->
        [one] 1 个用户
       *[other] { $added } 个用户
    } 分配到 { $owner }/{ $repo }#{ $number } { $duplicate ->
        [0] { "" }
        [one]
            { $added ->
                [0] （用户已被分配）
               *[other] （1 个用户已被分配）
            }
       *[other]
            { $added ->
                [0] （所有用户已被分配）
               *[other] （{ $duplicate } 个用户已被分配）
            }
    }
msg-issue-unassign-success =
    已从 { $owner }/{ $repo }#{ $number } 取消分配 { $removed ->
        [one] 1 个用户
       *[other] { $removed } 个用户
    } { $duplicate ->
        [0] { "" }
        [one]
            { $removed ->
                [0] （用户未被分配）
               *[other] （1 个用户未被分配）
            }
       *[other]
            { $removed ->
                [0] （所有用户均未被分配）
               *[other] （{ $duplicate } 个用户未被分配）
            }
    }
msg-issue-close-success = 已关闭议题 #{ $number }：“{ $title }”
msg-pr-couldnt_guess = 无法猜测合并请求编号，请指定
msg-pr-not_found = 找不到 PR
msg-pr-view-header =
    { STYLE("yellow") }{ $title } { STYLE("dark-grey") }#{ $number }{ STYLE("reset") }
    作者：{ STYLE("white") }{ $username }{ STYLE("reset") } { -dash } { $state ->
        [draft] { STYLE("light-grey") }草稿{ STYLE("reset") }
        [open] { STYLE("bright-green") }开启{ STYLE("reset") }
        [merged] { STYLE("bright-magenta") }已合并{ STYLE("reset") }
        [closed] { STYLE("bright-red") }已关闭{ STYLE("reset") }
       *[other] $state
    } { -dash } { STYLE("bright-green") }+{ $additions } { STYLE("bright-red") }-{ $deletions }{ STYLE("reset") }
    { OPT($head_branch) ->
       *[none] 合并到 `{ $base_branch }`
        [some] 从 `{ $head_branch }` 合并到 `{ $base_branch }`
    }
msg-pr-view-comment_count =
    { $comments ->
        [one] 1 条评论
       *[other] { $comments } 条评论
    }
msg-pr-status-merged = { STYLE("bright-magenta") }已由{ STYLE("reset") } { $merged_by } 于 { DATETIME($merged_at, dateStyle: "long", timeStyle: "long") } 合并
msg-pr-status-header =
    { $state ->
        [draft] { STYLE("light-grey") }草稿{ STYLE("reset") } { -dash } 无法合并草稿 PR
        [open]
            { STYLE("bright-green") }开启{ STYLE("reset") } { -dash } { $mergeable ->
               *[yes] 可以合并
                [no] { STYLE("bright-red") }合并冲突{ STYLE("reset") }
            }
        [closed] { STYLE("bright-red") }已关闭{ STYLE("reset") } { -dash } 重新开启以合并
       *[other] 未知
    }
msg-pr-status-entry =
    { $state ->
        [success] { STYLE("bright-green") }成功{ STYLE("reset") }
        [pending] { STYLE("yellow") }待处理{ STYLE("reset") }
        [warning] { STYLE("bright-yellow") }警告{ STYLE("reset") }
        [failure] { STYLE("bright-red") }失败{ STYLE("reset") }
        [skipped] { STYLE("grey") }跳过{ STYLE("RESET") }
        [error] { STYLE("bright-red") }错误{ STYLE("reset") }
       *[other] 未知
    } { -dash } { $context }
msg-pr-review-list-none = 无评审。
msg-pr-review-list-only_stale = 只有陈旧或已驳回的评审，请使用 --all 来显示它们。
msg-pr-review-list-review_header =
    { $review_type ->
        [approved] { STYLE("bright-green") }已批准{ STYLE("reset") }
        [changes-requested] { STYLE("bright-yellow") }请求变更{ STYLE("reset") }
        [comment] { STYLE("bright-yellow") }评论{ STYLE("reset") }
        [pending] { STYLE("light-grey") }待评审{ STYLE("reset") }
       *[other] 未知
    }，来自 { STYLE("bold") }{ $reviewer }{ STYLE("reset") }
    { STYLE("dark-grey") }{ $comments ->
        [one] 1 条评论
       *[other] { $comments } 条评论
    }，发表于 { DATETIME($timestamp, dateStyle: "long", timeStyle: "short") }{ STYLE("reset") } { $state ->
        [stale] { STYLE("bold") }（陈旧）{ STYLE("reset") }
        [dismissed] { STYLE("bold") }（已驳回）{ STYLE("reset") }
       *[other] { "" }
    }
msg-pr-review-list-comment_position = 在 { STYLE("bold") }{ $path }：{ $position }{ STYLE("reset") } 中：
msg-pr-review-list-comment_header =
    { STYLE("bold", "bright-cyan") }{ $commenter }{ STYLE("reset") } 评论了 { OPT($resolver) ->
       *[none] { "" }
        [some] （由 { $resolver } 解决）
    }：
msg-pr-create-cross_instance = 无法跨实例创建合并请求；基础分支位于 { $base_instance }，而头部分支跟踪的是 { $head_instance }
msg-pr-create-success = 已创建合并请求 #{ $number }：{ $title }
msg-pr-create-agit_success = 已创建合并请求：{ $title }
msg-pr-create-agit_push_cfg_question =
    是否要设置所需的 git 配置项，
    以便 `git push` 对此 PR 生效？
msg-pr-create-agit_push_cfg_prompt = （y/N/?）
    .yes =
        是
        是
        Y
        y
    .no =
        否
        否
        N
        n
    .help =
        帮助
        帮助
        H
        h
        ？
msg-pr-create-agit_force_push_warning =
    { STYLE("bold") }注意：{ STYLE("reset") }
      AGit PR 不支持 `git push --force[-with-lease]`。
      您可以使用 `git push -o force=true` 代替。
msg-pr-create-agit_push_cfg_help = 这将设置以下配置选项：
msg-pr-merge-commit_title_unsupported-rebase = 变基不支持提交标题
msg-pr-merge-commit_title_unsupported-ff = ff-only 不支持提交标题
msg-pr-merge-commit_title_unsupported-manual = 手动合并不支持提交标题
msg-pr-merge-default_message = 评审地址：{ $pr_url }
msg-pr-merge-success = 已将 PR #{ $number }“{ $title }”合并到“{ $base_branch }”
msg-pr-checkout-dirty = 无法检出 PR；工作目录存在未提交的更改
msg-pr-checkout-not_fork = 无法获取父仓库，{ $repo } 不是分叉仓库
msg-pr-checkout-success =
    已检出 PR #{ $number }：{ $title }
    { $new_branch ->
       *[yes] 在新分支 { $branch_name } 上
        [no] 已将分支更新到最新提交
    }
msg-pr-search-entry = #{ $number }：{ $title }（作者：{ $author }）
msg-pr-view-diff-volatile = 对差异所做的更改将不会保留
msg-repo-no_host_given = 找不到仓库，未指定主机
msg-repo-no_info_given =
    未指定仓库信息

    如果您尝试对当前目录中的仓库进行操作，请尝试添加一个指向
    Forgejo 实例的远程仓库。如果您有多个远程仓库，请尝试将其中一个设置为
    当前分支的上游。您也可以使用 `--host` 参数显式指定主机。
msg-repo-fallback_host-invalid_url = 警告：`FJ_FALLBACK_HOST` 未设置为有效的 URL
msg-repo-arg_no_owner = 仓库名称格式应为 [HOST/]OWNER/NAME
msg-repo-name_needed = 无法获取仓库名称，请指定
msg-repo-create-remote_exists = 名为“{ $remote_name }”的远程仓库已存在
msg-repo-create-success = 已在 { $url } 创建新仓库
msg-repo-create-detached_head = HEAD 不在任何分支上；无法推送到远程仓库
msg-repo-create-branch_invalid_utf8 = 分支名称包含无效的 UTF-8 字符
msg-repo-fork-conflicting_hosts = 主机 { $host_a } 和 { $host_b } 冲突，请仅指定一个
msg-repo-fork-success = 已将 { $parent_owner }/{ $parent_name } 分叉到 { $fork_name }
msg-repo-migrate-git_only = 从 `git` 服务迁移不支持除 LFS 之外的迁移项目。请指定其他服务或移除包含的项目
msg-repo-migrate-username_prompt = 用户名：
msg-repo-migrate-password_prompt = 密码：
msg-repo-migrate-token_prompt = 令牌：
msg-repo-migrate-migrating = 正在迁移...
msg-repo-migrate-success = 完成！在线查看：{ $url }
msg-repo-view-name = { $repo_name }
msg-repo-view-is_fork = 分叉自 { $parent }
msg-repo-view-is_mirror = 镜像自 { $mirror_of }
msg-repo-view-primary_language = 主要语言为 { $language }
msg-repo-view-stars =
    { $stars ->
        [one] 1 颗星
       *[other] { $stars } 颗星
    }
msg-repo-view-watching = { $watching } 人关注中
msg-repo-view-forks =
    { $forks ->
        [one] 1 个分叉
       *[other] { $forks } 个分叉
    }
msg-repo-view-issues =
    { $issues ->
        [one] 1 个议题
       *[other] { $issues } 个议题
    }
msg-repo-view-prs =
    { $pull_requests ->
        [one] 1 个 PR
       *[other] { $pull_requests } 个 PR
    }
msg-repo-view-releases =
    { $releases ->
        [one] 1 个版本发布
       *[other] { $releases } 个版本发布
    }
msg-repo-view-external_tracker = 议题跟踪器位于 { $url }
msg-repo-view-url = 在线查看：{ $url }
msg-repo-readme-none = 仓库没有 README
msg-repo-clone-preparing = { "   " }正在准备...
msg-repo-clone-downloading = { " " }正在下载... { NUMBER($percent, maximumFractionDigits: 2) }%（{ NUMBER($size, maximumFractionDigits: 2) }{ $units }）
msg-repo-clone-resolving = { "   " }正在解析... { NUMBER($percent, maximumFractionDigits: 2) }%
msg-repo-clone-finishing_up = 正在完成...
msg-repo-clone-success = 已将 { $repo } 克隆到 { $path }
msg-repo-star-success = 已点赞 { $owner }/{ $repo }！
msg-repo-unstar-success = 已取消点赞 { $owner }/{ $repo }！
msg-repo-delete-confirmation_prompt = 您确定要删除 { $owner }/{ $name } 吗？（y/N）
    .yes =
        是
        是
        Y
        y
    .no =
        否
        否
        N
        n
msg-repo-delete-success = 已删除 { $owner }/{ $repo }
msg-repo-delete-cancelled = 未删除
msg-repo-label-view-archived = （已归档）
msg-repo-label-view-no_description = （无描述）
msg-repo-label-create-success = 成功创建标签 { $label }
msg-repo-label-delete-success = 成功删除标签 { $label }
msg-repo-label-edit-success = 已编辑标签：{ $label }
msg-user-search-page_zero = 没有第 0 页
msg-user-search-fail = 搜索失败
msg-user-search-none = 没有用户匹配该查询
msg-user-search-page_too_high =
    { $total_pages ->
        [one] 只有 1 页
       *[other] 只有 { $total_pages } 页
    }
msg-user-search-footer =
    显示第 { STYLE("bold") }{ $first_index }{ -dash }{ $last_index }{ STYLE("reset") } 条结果，共 { STYLE("bold") }{ $total_results }{ STYLE("reset") } 条（{ $page }/{ $total_pages }）
    { $more ->
        [yes] 使用 --page 标志查看更多
       *[no] { "" }
    }
msg-user-view-header =
    { STYLE("bright-cyan", "bold") }{ $username }{ STYLE("reset") } { OPT($pronouns) ->
       *[none] { "" }
        [some] { STYLE("light-grey") } { -dash } { STYLE("bold") }{ $pronouns }{ STYLE("reset") }
    }
    { $followers ->
        [one] { STYLE("bold") }1{ STYLE("reset") } 个粉丝
       *[other] { STYLE("bold") }{ $followers }{ STYLE("reset") } 个粉丝
    } { -dash } { STYLE("bold") }{ $following }{ STYLE("reset") } 人关注
    { OPT($website) ->
       *[none]
            { OPT($email) ->
               *[none] { "" }
                [some] { STYLE("bold") }{ $email }{ STYLE("reset") }
            }
        [some]
            { OPT($email) ->
               *[none] { STYLE("bold") }{ $website }{ STYLE("reset") }
                [some] { STYLE("bold") }{ $website }{ STYLE("reset") } { -dash } { STYLE("bold") }{ $email }{ STYLE("reset") }
            }
    }
msg-user-view-joined_on = 于 { STYLE("bold") }{ DATETIME($joined, dateStyle: "medium") }{ STYLE("reset") } 加入
msg-user-follow-success = 已关注 { $username }
msg-user-unfollow-success = 已取消关注 { $username }
msg-user-following-none-other = { $user } 没有关注任何人
msg-user-following-none-self = 您还没有关注任何人
msg-user-following-other = { $user } 关注的人：
msg-user-following-self = 您关注的人：
msg-user-followers-none-other = { $user } 没有粉丝
msg-user-followers-none-self = 您还没有粉丝 :(
msg-user-followers-other = 关注 { $user } 的人：
msg-user-followers-self = 关注您的人：
msg-user-block-success = 已屏蔽 { $user }
msg-user-unblock-success = 已解除屏蔽 { $user }
msg-user-repos-none-starred-other = { $name } 未点赞任何仓库
msg-user-repos-none-starred-self = 您还没有点赞任何仓库
msg-user-repos-none-other = { $name } 没有任何仓库
msg-user-repos-none-self = 您没有任何仓库
msg-user-repos-list_footer =
    显示第 { STYLE("bold") }{ $first_index }{ -dash }{ $last_index }{ STYLE("reset") } 条结果，共 { STYLE("bold") }{ $total_results }{ STYLE("reset") } 条（{ $page }/{ $total_pages }）
    { $more ->
        [yes] 使用 --page 标志查看更多
       *[no] { "" }
    }
msg-user-orgs-none-other = { $user } 还不是任何组织的成员
msg-user-orgs-none-self = 您还不是任何组织的成员
msg-user-orgs-count =
    { $organizations ->
        [one] 1 个组织
       *[other] { $organizations } 个组织
    }
msg-activity-created_fork = { STYLE("bold") }{ $actor }{ STYLE("reset") } 将仓库 { STYLE("bold", "yellow") }{ $parent_repo_name }{ STYLE("reset") } 分叉到 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") }
msg-activity-created_mirror = { STYLE("bold") }{ $actor }{ STYLE("reset") } 创建了镜像 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") }
msg-activity-created_repo = { STYLE("bold") }{ $actor }{ STYLE("reset") } 创建了仓库 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") }
msg-activity-renamed_repo = { STYLE("bold") }{ $actor }{ STYLE("reset") } 将仓库从 { STYLE("bold", "yellow") }"{ $old_name }"{ STYLE("reset") } 重命名为 { STYLE("bold", "yellow") }{ $new_name }{ STYLE("reset") }
msg-activity-starred_repo = { STYLE("bold") }{ $actor }{ STYLE("reset") } 点赞了仓库 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") }
msg-activity-watched_repo = { STYLE("bold") }{ $actor }{ STYLE("reset") } 关注了仓库 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") }
msg-activity-pushed_commit = { STYLE("bold") }{ $actor }{ STYLE("reset") } 推送到 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") } 上的 { STYLE("bold", "bright-cyan") }{ $branch }{ STYLE("reset") }
msg-activity-created_issue = { STYLE("bold") }{ $actor }{ STYLE("reset") } 开启了议题 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-created_pr = { STYLE("bold") }{ $actor }{ STYLE("reset") } 创建了合并请求 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-transferred_repo = { STYLE("bold") }{ $actor }{ STYLE("reset") } 将仓库 { STYLE("bold", "yellow") }"{ $old_name }"{ STYLE("reset") } 转移至 { STYLE("bold", "yellow") }{ $new_name }{ STYLE("reset") }
msg-activity-pushed_tag = { STYLE("bold") }{ $actor }{ STYLE("reset") } 将标签 { STYLE("bold", "bright-cyan") }{ $tag_name }{ STYLE("reset") } 推送到 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") }
msg-activity-commented_issue = { STYLE("bold") }{ $actor }{ STYLE("reset") } 评论了议题 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-merged_pr = { STYLE("bold") }{ $actor }{ STYLE("reset") } 合并了合并请求 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-closed_issue = { STYLE("bold") }{ $actor }{ STYLE("reset") } 关闭了议题 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-reopened_issue = { STYLE("bold") }{ $actor }{ STYLE("reset") } 重新开启了议题 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-closed_pr = { STYLE("bold") }{ $actor }{ STYLE("reset") } 关闭了 PR { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-reopened_pr = { STYLE("bold") }{ $actor }{ STYLE("reset") } 重新开启了 PR { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-deleted_tag = { STYLE("bold") }{ $actor }{ STYLE("reset") } 从 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") } 删除了标签 { STYLE("bold", "bright-cyan") }{ $tag_name }{ STYLE("reset") }
msg-activity-deleted_branch = { STYLE("bold") }{ $actor }{ STYLE("reset") } 从 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") } 删除了分支 { STYLE("bold", "bright-cyan") }{ $branch }{ STYLE("reset") }
msg-activity-approved_pr = { STYLE("bold") }{ $actor }{ STYLE("reset") } 已批准 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-rejected_pr = { STYLE("bold") }{ $actor }{ STYLE("reset") } 对 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") } 提出了更改建议
msg-activity-commented_pr = { STYLE("bold") }{ $actor }{ STYLE("reset") } 评论了合并请求 { STYLE("bold", "yellow") }{ $repo_name }#{ $number }{ STYLE("reset") }
msg-activity-created_release = { STYLE("bold") }{ $actor }{ STYLE("reset") } 在 { STYLE("bold", "yellow") }{ $repo_name }{ STYLE("reset") } 上创建了版本发布 { STYLE("bold", "bright-cyan") }{ $release_name }{ STYLE("reset") }
msg-user-edit-name-removal_hint = 使用 --unset 从您的个人资料中移除姓名
msg-user-edit-pronouns-removal_hint = 使用 --unset 从您的个人资料中移除代词
msg-user-edit-location-removal_hint = 使用 --unset 从您的个人资料中移除位置信息
msg-user-edit-website-removal_hint = 使用 --unset 从您的个人资料中移除网站
msg-user-key-list-count = 密钥总数：{ $keys }
msg-user-key-list-header = { STYLE("bold") }密钥 { STYLE("bright-magenta") }{ $id }{ STYLE("reset") }
msg-user-key-list-title = { STYLE("bold") }标题：{ STYLE("reset") }       { STYLE("bright-cyan") }{ $title }{ STYLE("reset") }
msg-user-key-list-created_at = { STYLE("bold") }创建时间：{ STYLE("reset") }  { STYLE("bright-cyan") }{ DATETIME($created_at, dateStyle: "short", timeStyle: "medium") }{ STYLE("reset") }
msg-user-key-list-type = { STYLE("bold") }类型：{ STYLE("reset") }        { STYLE("bright-cyan") }{ $key_type }{ STYLE("reset") }
msg-user-key-list-fingerprint = { STYLE("bold") }指纹：{ STYLE("reset") } { STYLE("bright-cyan") }{ $fingerprint }{ STYLE("reset") }
msg-user-key-delete-success = 已成功删除 ID 为 { $id } 的密钥
msg-user-key-upload-home_not_found = 无法定位主目录。请为密钥文件提供显式路径。
msg-user-key-upload-keys_not_found = 未找到密钥。
msg-user-key-upload-confirm_key_file_prompt =
    猜测的密钥文件：{ $path }
    看起来是否正确？
    .yes =
        是
        是
        Y
        y
    .no =
        否
        否
        N
        n
msg-user-key-add-file_unconfirmed = 用户未确认猜测的密钥文件。
msg-user-key-add-unexpected_extension =
    “{ $path }”不以“.pub”结尾。您确定这不是私钥吗？
     如果您仍要继续，请添加 --force。
msg-user-key-add-invalid_key =
    “{ $path }”看起来像私钥或无效数据！
     如果您仍要继续，请添加 --force。
msg-user-key-add-no_title = 无法猜测密钥标题，请明确提供一个并检查您的密钥文件。
msg-user-key-upload-confirm_key_title_prompt =
    猜测的标题：{ STYLE("bright-cyan") }{ $title }{ STYLE("reset") }
    看起来是否正确？
    .yes =
        是
        是
        Y
        y
    .no =
        否
        否
        N
        n
msg-user-key-add-title_unconfirmed = 用户未确认猜测的标题。
msg-user-key-add-success = 密钥创建成功！
msg-user-gpg-list-count = 密钥总数：{ $keys }
msg-user-gpg-list-header = { STYLE("bold") }密钥 { STYLE("bright-magenta") }{ $id }{ STYLE("reset") }
msg-user-gpg-list-key_id = { STYLE("bold") }密钥 ID：{ STYLE("reset") }              { STYLE("bright-cyan") }{ $key_id }{ STYLE("reset") }
msg-user-gpg-list-can_sign =
    { STYLE("bold") }可签名：{ STYLE("reset") }            { $can_sign ->
        [yes] { STYLE("bright-green") }是{ STYLE("reset") }
       *[no] { STYLE("bright-red") }否{ STYLE("reset") }
    }
msg-user-gpg-list-can_encrypt_comms =
    { STYLE("bold") }可加密通信：{ STYLE("reset") }   { $can_encrypt_comms ->
        [yes] { STYLE("bright-green") }是{ STYLE("reset") }
       *[no] { STYLE("bright-red") }否{ STYLE("reset") }
    }
msg-user-gpg-list-can_encrypt_storage =
    { STYLE("bold") }可加密存储：{ STYLE("reset") } { $can_encrypt_storage ->
        [yes] { STYLE("bright-green") }是{ STYLE("reset") }
       *[no] { STYLE("bright-red") }否{ STYLE("reset") }
    }
msg-user-gpg-list-can_certify =
    { STYLE("bold") }可认证：{ STYLE("reset") }         { $can_certify ->
        [yes] { STYLE("bright-green") }是{ STYLE("reset") }
       *[no] { STYLE("bright-red") }否{ STYLE("reset") }
    }
msg-user-gpg-list-verified =
    { STYLE("bold") }已验证：{ STYLE("reset") }            { $verified ->
        [yes] { STYLE("bright-green") }是{ STYLE("reset") }
       *[no] { STYLE("bright-red") }否{ STYLE("reset") }
    }
msg-user-gpg-list-email =
    { STYLE("bright-cyan") }{ $email }{ STYLE("reset") } { $verified ->
        [yes] 已验证
       *[no] 未验证
    }
msg-user-gpg-list-subkey = { STYLE("bold") }子密钥 { STYLE("bright-magenta") }{ $id }{ STYLE("reset") }：
msg-user-gpg-upload-exporting = 正在导出密钥...
msg-user-gpg-upload-export_failed =
    导出密钥失败。{ OPT($status_code) ->
       *[none] { "" }
        [some] GPG 状态：{ $status_code }
    }
msg-user-gpg-upload-success = 密钥添加成功！
msg-user-gpg-verify-fetching_token = 正在获取验证令牌...
msg-user-gpg-verify-signing_token = 正在使用密钥“{ $key_name }”签署验证令牌...
msg-user-gpg-verify-signing_failed =
    签署验证令牌失败。{ OPT($status_code) ->
       *[none] { "" }
        [some] GPG 状态：{ $status_code }
    }
msg-user-gpg-verify-key_to_verify = 正在验证此密钥：
msg-user-gpg-verify-success = 验证成功！
msg-user-gpg-delete-confirmation_prompt = 删除 GPG 密钥将导致该密钥签名的所有提交变为未验证！是否继续？
    .yes =
        是
        是
        Y
        y
    .no =
        否
        否
        N
        n
msg-user-gpg-delete-unconfirmed = 用户中止了进程。
msg-user-gpg-delete-success = ID 为 { $id } 的密钥已成功删除。
msg-release-create-must_specify_tag = 必须使用 `--tag` 或 `--create-tag` 选择标签
msg-release-create-tag_flags_conflict = “--tag”和“--create-tag”互斥，请仅选择其中一个
msg-release-create-success = 已创建版本发布 { $name }
msg-release-list-entry =
    { $name } { $state ->
       *[neither] { "" }
        [draft] （草稿）
        [prerelease] （预发布）
        [both] （草稿，预发布）
    }
msg-release-view-header =
    { $name }
    作者：{ $author }，版本发布于 { DATETIME($created_at, dateStyle: "long") }
msg-release-asset-create-success = 已将附件“{ $asset }”添加到 { $release }
msg-release-asset-delete-success = 已从 { $release } 中移除附件“{ $asset }”
msg-release-asset-download-success =
    { OPT($file) ->
       *[none] 已下载 { $asset }
        [some] 已将 { $asset } 下载到 { $file }
    }
msg-tag-create-success = 已创建标签 { $name }
msg-tag-delete-success = 已删除标签 { $name }
msg-version-update_check-hint = 使用 `fj version --check` 检查新版本
msg-version-update_check-current = 已是最新！
msg-version-update_check-behind =
    新版本可用：{ $new_version }
    获取地址：{ $url }
msg-version-update_check-ahead = 您领先于最新的已发布版本
msg-wiki-clone-success = 已将 { $repo } 的 wiki 克隆到 { $path }
help-arg-remote = 指向要操作的仓库的本地 git 远程仓库
help-arg-repo = 要操作的仓库
help-cmd-auth-login = 登录到实例
help-cmd-auth-login-long =
    登录到实例

    在浏览器中打开认证页面
help-cmd-auth-logout = 删除实例的登录信息
help-cmd-auth-use_ssh = 启用或禁用在特定实例中默认使用 SSH
help-cmd-auth-add_token = 为实例添加应用程序令牌
help-cmd-auth-add_token-long =
    为实例添加应用程序令牌

    如果 `fj auth login` 无效，请使用此选项。
help-arg-auth-add_token-token = 要添加的密钥。如果未提供，将从标准输入读取密钥
help-cmd-auth-list = 列出您当前已登录的所有实例
help-cmd-actions-tasks = 列出仓库上的任务
help-arg-actions-tasks-page = 要显示的页码。每页最多包含 20 个任务
help-cmd-actions-variables = 列出并管理变量
help-cmd-actions-variables-list = 列出变量
help-arg-actions-variables-list-verbose = 同时打印 owner_id 和 repo_id
help-cmd-actions-variables-create = 创建新变量
help-arg-actions-variables-create-name = 新变量的名称
help-arg-actions-variables-create-data = 要保存到变量中的数据。省略则调用编辑器
help-arg-actions-variables-create-force = 覆盖现有变量
help-cmd-actions-variables-delete = 删除变量
help-arg-actions-variables-delete-name = 要删除的变量
help-cmd-actions-dispatch = 调度工作流程
help-arg-actions-dispatch-name = 要调度的工作流程名称
help-arg-actions-dispatch-ref = 要调度工作流程的 Git 修订版本
help-arg-actions-dispatch-inputs = 作为运行输入的值
help-cmd-actions-secrets = 列出并管理机密
help-cmd-actions-secrets-list = 列出机密
help-cmd-actions-secrets-create = 创建新的操作机密
help-arg-actions-secrets-create-name = 新机密的名称
help-arg-actions-secrets-create-data = 要保存到机密中的数据
help-cmd-actions-secrets-delete = 删除操作机密
help-arg-actions-secrets-delete-name = 要删除的机密
help-cmd-org-list = 列出所有组织
help-arg-org-list-page = 要查看的结果页码
help-arg-org-list-only_member_of = 仅列出您是其成员的组织
help-cmd-org-view = 查看组织信息
help-arg-org-view-name = 要查看的组织名称
help-arg-org-options-full_name = 组织的显示名称
help-arg-org-options-full_name-long =
    组织的显示名称

    这没有 `name` 参数的限制，可以包含任何 UTF-8 文本。
help-arg-org-options-description = 组织的描述
help-arg-org-options-email = 组织的联系电子邮件
help-arg-org-options-location = 组织的位置
help-arg-org-options-website = 组织的网站
help-arg-org-options-visibility = 组织的可见性
help-arg-org-options-visibility-long =
    组织的可见性

    公共组织任何人都可以查看，受限组织仅登录用户可以查看，私有组织仅该组织的成员可以查看。
help-arg-org-options-admin_can_change_team_access = 仓库管理员是否可以更改组织团队对其的访问权限
help-cmd-org-create = 创建新组织
help-arg-org-create-name = 组织的用户名
help-arg-org-create-name-long =
    组织的用户名

    只能包含字母数字字符、短横线、下划线或句点。必须以字母数字字符开头和结尾，且不能有连续的短横线、下划线或句点。

    如果您想要一个不受这些限制的名称，请参阅 `--full-name` 选项。
help-cmd-org-edit = 编辑组织信息
help-arg-org-edit-name = 要编辑的组织名称
help-arg-org-edit-name-long =
    要编辑的组织名称

    请注意这是用户名，*不是*显示名称。
help-cmd-org-activity = 查看组织中的活动
help-arg-org-activity-name = 要查看活动的组织名称
help-cmd-org-members = 列出组织成员
help-arg-org-members-org = 要查看成员的组织名称
help-arg-org-members-page = 要查看的结果页码
help-cmd-org-visibility = 查看并更改您在组织中的成员可见性
help-arg-org-visibility-org = 要查看您可见性的组织名称
help-arg-org-visibility-set = 为自己设置新的可见性
help-cmd-org-label-list = 列出组织使用的所有议题标签
help-arg-org-label-list-org = 要列出标签的组织名称
help-cmd-org-label-add = 向组织添加新的议题标签
help-arg-org-label-add-org = 要添加标签的组织名称
help-arg-org-label-add-name = 要添加的标签名称
help-arg-org-label-add-color = 要添加的标签的十六进制颜色代码
help-arg-org-label-add-description = 标签用途的描述
help-arg-org-label-add-exclusive = 如果此标签命名为 { "`{scope}/{name}`" }，则使其与同一作用域的其他标签互斥
help-cmd-org-label-edit = 编辑组织使用的议题标签
help-arg-org-label-edit-org = 标签所属的组织名称
help-arg-org-label-edit-name = 要编辑的标签名称
help-arg-org-label-edit-new_name = 为标签设置新名称
help-arg-org-label-edit-color = 为标签设置新的十六进制颜色代码
help-arg-org-label-edit-description = 设置标签用途的描述
help-arg-org-label-edit-exclusive = 设置此标签是否与同一作用域的其他标签互斥
help-arg-org-label-edit-archived = 设置此标签是否已归档
help-cmd-org-label-rm = 从组织移除议题标签
help-arg-org-label-rm-org = 标签所属的组织名称
help-arg-org-label-rm-label = 要从组织移除的标签名称
help-cmd-org-repo-list = 列出该组织拥有的所有仓库
help-arg-org-repo-list-org = 要列出仓库的组织名称
help-arg-org-repo-list-page = 要查看的结果页码
help-cmd-org-repo-create = 在此组织中创建新仓库
help-arg-org-repo-create-org = 要创建仓库的组织名称
help-cmd-org-team-list = 查看组织中的所有团队
help-arg-org-team-list-org = 要列出团队的组织名称
help-cmd-org-team-view = 查看单个团队的信息
help-arg-org-team-view-org = 团队所属的组织名称
help-arg-org-team-view-name = 要查看的团队名称
help-arg-org-team-options-description = 团队职责的描述
help-arg-org-team-options-read_permissions = 授予该团队的读权限列表，以逗号分隔
help-arg-org-team-options-read_permissions-long =
    授予该团队的读权限列表，以逗号分隔

    权限列表：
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

    或者，您可以使用 `all` 允许所有读权限。
help-arg-org-team-options-write_permissions = 授予该团队的读写权限列表，以逗号分隔
help-arg-org-team-options-write_permissions-long =
    授予该团队的读写权限列表，以逗号分隔

    权限列表：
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

    或者，您可以使用 `all` 允许所有读写权限
help-cmd-org-team-create = 创建新团队
help-arg-org-team-create-org = 要创建团队的组织名称
help-arg-org-team-create-name = 新团队的名称
help-arg-org-team-create-name-long =
    新团队的名称

    只能包含字母数字字符
help-arg-org-team-create-can_create_repos = 允许该团队成员在组织中创建仓库
help-arg-org-team-create-include_all_repos = 授予该团队对所有仓库的访问权限
help-arg-org-team-create-admin = 授予该团队在组织中的管理员权限
help-cmd-org-team-edit = 编辑团队信息和权限
help-arg-org-team-edit-org = 团队所属的组织名称
help-arg-org-team-edit-name = 要编辑的团队名称
help-arg-org-team-edit-can_create_repos = 允许该团队成员在组织中创建仓库
help-arg-org-team-edit-include_all_repos = 授予该团队对所有仓库的访问权限
help-arg-org-team-edit-admin = 授予该团队在组织中的管理员权限
help-cmd-org-team-delete = 从组织删除团队
help-cmd-org-team-delete-long =
    从组织删除团队

    请注意，这不会删除团队拥有的仓库！
help-arg-org-team-delete-org = 团队所属的组织名称
help-arg-org-team-delete-name = 要删除的团队名称
help-cmd-org-team-repo-list = 列出该团队可以访问的所有仓库
help-arg-org-team-repo-list-org = 团队所属的组织名称
help-arg-org-team-repo-list-team = 要查看仓库的团队名称
help-arg-org-team-repo-list-page = 要查看的结果页码
help-cmd-org-team-repo-add = 向团队添加现有仓库的访问权限
help-arg-org-team-repo-add-org = 团队所属的组织名称
help-arg-org-team-repo-add-team = 要添加仓库的团队名称
help-arg-org-team-repo-add-repo = 要添加到团队的仓库名称
help-cmd-org-team-repo-rm = 从团队移除仓库的访问权限
help-cmd-org-team-repo-rm-long =
    从团队移除仓库的访问权限

    请注意，这不会删除仓库！
help-arg-org-team-repo-rm-org = 团队所属的组织名称
help-arg-org-team-repo-rm-team = 要移除仓库的团队名称
help-arg-org-team-repo-rm-repo = 要从团队移除的仓库名称
help-cmd-org-team-member-list = 列出团队的所有成员
help-arg-org-team-member-list-org = 团队所属的组织名称
help-arg-org-team-member-list-team = 要查看成员的团队名称
help-arg-org-team-member-list-page = 要查看的结果页码
help-cmd-org-team-member-add = 向团队添加成员
help-arg-org-team-member-add-org = 团队所属的组织名称
help-arg-org-team-member-add-team = 要添加用户的团队名称
help-arg-org-team-member-add-user = 要添加到团队的用户名称
help-cmd-org-team-member-rm = 从团队移除成员
help-arg-org-team-member-rm-org = 团队所属的组织名称
help-arg-org-team-member-rm-team = 要移除用户的团队名称
help-arg-org-team-member-rm-user = 要从团队移除的用户名称
help-cmd-issue-create = 在仓库上创建新议题
help-arg-issue-create-title = 议题标题
help-arg-issue-create-body = 议题的正文
help-arg-issue-create-body-long =
    议题的正文

    省略此项将打开编辑器，除非指定了 --body-file。
help-arg-issue-create-body_file = 从中读取议题正文的文件
help-arg-issue-create-template = 创建议题时使用的模板
help-arg-issue-create-template-long =
    创建议题时使用的模板

    如果仓库已禁用空白议题，则此标志为必填项。
help-arg-issue-create-no_template = 对此议题不使用模板
help-arg-issue-create-no_template-long =
    对此议题不使用模板

    如果仓库已禁用空白议题，此操作将失败。
help-arg-issue-create-repo = 要创建此议题的仓库
help-arg-issue-create-web = 在浏览器中打开议题创建页面
help-cmd-issue-view = 查看议题信息
help-arg-issue-view-issue = 要查看的议题
help-cmd-issue-view-body = 查看议题的标题和正文。默认选项
help-cmd-issue-view-comment = 查看特定评论
help-cmd-issue-view-comments = 列出所有评论
help-cmd-issue-search = 在仓库中搜索议题
help-arg-issue-search-repo = 要搜索的仓库
help-arg-issue-search-state = 按状态筛选议题。默认：open
help-cmd-issue-templates = 列出仓库中的议题模板
help-arg-issue-templates-repo = 要查看模板的仓库
help-cmd-issue-edit = 编辑议题
help-cmd-issue-edit-title = 编辑议题标题
help-cmd-issue-edit-body = 编辑议题的文本内容
help-cmd-issue-edit-comment = 编辑议题上的评论
help-cmd-issue-edit-labels = 编辑议题的标签
help-arg-issue-edit-labels-add = 要添加的标签
help-arg-issue-edit-labels-rm = 要移除的标签
help-cmd-issue-comment = 在议题上添加评论
help-arg-issue-comment-issue = 要评论的议题
help-arg-issue-comment-body = 评论的文本内容
help-arg-issue-comment-body-long =
    评论的文本内容

    省略此项将打开编辑器，除非指定了 --body-file。
help-arg-issue-comment-body_file = 从中读取评论文本内容的文件
help-cmd-issue-assign = 将用户分配给议题
help-arg-issue-assign-issue = 要分配用户的议题
help-arg-issue-assign-users = 要分配给此议题的用户名
help-cmd-issue-unassign = 取消将用户分配给议题
help-arg-issue-unassign-issue = 要取消分配用户的议题
help-arg-issue-unassign-users = 要从此议题取消分配的用户名
help-cmd-issue-close = 关闭议题
help-arg-issue-close-issue = 要关闭的议题
help-arg-issue-close-with_msg = 关闭前要在议题上留下的评论
help-cmd-issue-browse = 在浏览器中打开议题
help-cmd-pr-view = 查看合并请求的内容
help-arg-pr-view-id = 要查看的合并请求
help-cmd-pr-view-body = 查看合并请求的标题和正文
help-cmd-pr-view-comment = 查看合并请求上的评论
help-arg-pr-view-comment-idx = 要查看的评论索引，从 0 开始
help-cmd-pr-view-comments = 查看合并请求上的所有评论
help-cmd-pr-view-labels = 查看应用于合并请求的标签
help-cmd-pr-view-diff = 查看合并请求的基础分支和头部分支之间的差异
help-arg-pr-view-diff-patch = 以补丁格式获取差异
help-arg-pr-view-diff-editor = 在文本编辑器中查看差异
help-cmd-pr-view-files = 查看合并请求中更改的文件
help-cmd-pr-view-commits = 查看合并请求中的提交
help-arg-pr-view-commits-oneline = 每行显示一个提交
help-cmd-pr-status = 查看合并请求的可合并性和 CI 状态
help-arg-pr-status-id = 要查看的合并请求
help-arg-pr-status-wait = 等待所有检测完成后退出
help-cmd-pr-review = 管理合并请求上的评审
help-arg-pr-review-id = 要操作的合并请求
help-cmd-pr-review-list = 列出合并请求上的评审
help-arg-pr-review-list-comments = 列出合并请求评审中的内联评论
help-arg-pr-review-list-all = 包含所有评审，包括陈旧的和已驳回的
help-cmd-pr-create = 创建新的合并请求
help-arg-pr-create-base = 要合并到的分支
help-arg-pr-create-head = 要拉取更改的分支
help-arg-pr-create-title = 新合并请求的标题
help-arg-pr-create-title-long =
    新合并请求的标题

    以 "WIP: " 为前缀将此 PR 标记为草稿。
help-arg-pr-create-body = 合并请求的正文
help-arg-pr-create-body-long =
    合并请求的正文

    省略此项将打开编辑器，除非指定了 --body-file。
help-arg-pr-create-body_file = 要从中读取的议题正文文件
help-arg-pr-create-autofill = 从提交中自动填充 PR 的标题和正文
help-arg-pr-create-autofill-long =
    从提交中自动填充 PR 的标题和正文

    如果只有一个提交，则 PR 将匹配其标题和内容。
    否则标题将为分支标题，内容将包含每个提交消息的列表。
help-arg-pr-create-repo = 要创建此合并请求的仓库
help-arg-pr-create-web = 在浏览器中打开 PR 创建页面
help-arg-pr-create-agit = 使用 AGit 工作流打开 PR
help-cmd-pr-merge = 合并合并请求
help-arg-pr-merge-pr = 要合并的合并请求
help-arg-pr-merge-method = 要使用的合并方式
help-arg-pr-merge-delete = 之后是否删除相应分支的选项
help-arg-pr-merge-title = 要创建的合并或压缩提交的标题
help-arg-pr-merge-message = 要创建的合并或压缩提交的正文
help-cmd-pr-checkout = 在新分支中检出合并请求
help-arg-pr-checkout-pr = 要检出的合并请求
help-arg-pr-checkout-pr-long =
    要检出的合并请求

    以 ^ 为前缀以获取来自父仓库的合并请求。
help-arg-pr-checkout-branch_name = 新创建分支的名称
help-arg-pr-checkout-branch_name-long =
    新创建分支的名称

    默认为以主机 URL、仓库所有者和 PR 编号命名。
help-arg-pr-checkout-ssh = 使用 SSH 而不是 HTTP(S) 拉取提交
help-arg-pr-checkout-identity_file = 通过 SSH 克隆时要使用的 SSH 密钥文件
help-cmd-pr-comment = 在合并请求上添加评论
help-arg-pr-comment-pr = 要评论的合并请求
help-arg-pr-comment-body = 评论的文本内容
help-arg-pr-comment-body-long =
    评论的文本内容

    省略此项将打开编辑器，除非指定了 --body-file。
help-arg-pr-comment-body_file = 从中读取评论文本内容的文件
help-cmd-pr-assign = 将用户分配给合并请求
help-arg-pr-assign-users = 要分配给此 PR 的用户名
help-cmd-pr-unassign = 取消将用户分配给合并请求
help-arg-pr-unassign-users = 要从此 PR 取消分配的用户名
help-cmd-pr-edit = 编辑合并请求的内容
help-arg-pr-edit-pr = 要编辑的合并请求
help-cmd-pr-edit-title = 编辑标题
help-arg-pr-edit-title-new_title = 新的 PR 标题
help-arg-pr-edit-title-new_title-long =
    新的 PR 标题

    省略此项将在编辑器中打开当前标题。
help-cmd-pr-edit-body = 编辑正文
help-arg-pr-edit-body-new_body = 新的 PR 正文
help-arg-pr-edit-body-new_body-long =
    新的 PR 正文

    省略此项将在编辑器中打开当前正文。
help-cmd-pr-edit-comment = 编辑评论
help-arg-pr-edit-comment-idx = 要编辑的评论索引，从 0 开始
help-arg-pr-edit-comment-new_body = 新的评论正文
help-arg-pr-edit-comment-new_body-long =
    新的评论正文

    省略此项将在编辑器中打开当前正文。
help-cmd-pr-edit-labels = 编辑应用的标签
help-arg-pr-edit-labels-add = 要添加的标签
help-arg-pr-edit-labels-rm = 要移除的标签
help-cmd-pr-close = 关闭合并请求，不合并
help-arg-pr-close-pr = 要关闭的合并请求
help-arg-pr-close-with_msg = 关闭前要添加的评论
help-arg-pr-close-with_msg-long =
    关闭前要添加的评论

    不提供参数将打开编辑器
help-cmd-pr-browse = 在浏览器中打开合并请求
help-arg-pr-browse-id = 要在浏览器中打开的合并请求
help-cmd-pr-search = 搜索仓库的合并请求
help-arg-pr-search-state = 按状态筛选 PR。默认：open
help-arg-pr-search-repo = 要搜索的仓库
help-cmd-repo-create = 创建新仓库
help-arg-repo-create-remote = 为新仓库创建具有给定名称的新远程仓库
help-arg-repo-create-push = 将当前分支推送到新仓库的默认分支
help-arg-repo-create-push-long =
    将当前分支推送到新仓库的默认分支

    隐含 `--remote=origin`（手动设置远程将覆盖此项）
help-arg-repo-create-ssh = 为新远程仓库使用 SSH 而不是 HTTP(S)
help-cmd-repo-fork = 将仓库分叉到您的账号
help-cmd-repo-migrate = 迁移或镜像现有仓库
help-arg-repo-migrate-repo = 要迁移的仓库 URL
help-arg-repo-migrate-name = 新镜像的名称，以及可选的所属组织或用户
help-arg-repo-migrate-mirror = 是否镜像仓库而不是迁移它
help-arg-repo-migrate-private = 新迁移是否应为私有
help-arg-repo-migrate-include = 要包含的以逗号分隔的项目列表。默认为仅 git 数据
help-arg-repo-migrate-include-long =
    要包含的以逗号分隔的项目列表。默认为仅 git 数据

    这些包括 `lfs`、`wiki`、`issues`、`prs`、`milestones`、`labels` 和 `releases`。
    您可以使用 `all` 包含所有内容。
help-arg-repo-migrate-lfs_endpoint = 从中获取 LFS 文件的 URL
help-arg-repo-migrate-service = 原始仓库所在的 Git 服务类型。默认为 `git`
help-arg-repo-migrate-token = 如果启用，将从标准输入读取访问令牌以用于获取
help-arg-repo-migrate-token-long =
    如果启用，将从标准输入读取访问令牌以用于获取

    与 `--login` 互斥
help-arg-repo-migrate-login = 如果启用，将从标准输入读取用户名和密码以用于获取
help-arg-repo-migrate-login-long =
    如果启用，将从标准输入读取用户名和密码以用于获取

    与 `--token` 互斥。

    不建议使用此方法，应尽可能使用 `--token`。
help-cmd-repo-view = 查看仓库信息
help-cmd-repo-readme = 查看仓库的 README
help-cmd-repo-clone = 在本地克隆仓库代码
help-arg-repo-clone-ssh = 通过 SSH 而不是 HTTP(S) 克隆仓库
help-arg-repo-clone-identity_file = 通过 SSH 克隆时要使用的 SSH 密钥文件
help-cmd-repo-star = 为仓库点赞
help-cmd-repo-unstar = 取消仓库的点赞
help-cmd-repo-delete = 删除仓库
help-cmd-repo-delete-long =
    删除仓库

    此操作无法撤消！
help-cmd-repo-browse = 在浏览器中打开仓库页面
help-cmd-repo-labels = 管理仓库的议题标签
help-cmd-repo-labels-view = 显示仓库的标签
help-arg-repo-labels-view-archived = 显示已归档的标签
help-cmd-repo-labels-create = 创建新标签
help-arg-repo-labels-create-name = 新标签的名称。您可以在此包含 '/' 来为标签划分命名空间
help-arg-repo-labels-create-color = 新标签的颜色，十六进制格式
help-arg-repo-labels-create-description = 新标签的描述。如果未提供参数，则打开编辑器
help-arg-repo-labels-create-exclusive = 使此标签与同一命名空间中的其他标签互斥
help-arg-repo-labels-create-archived = 创建已归档的标签
help-cmd-repo-labels-delete = 删除标签
help-arg-repo-labels-delete-id = 要删除的标签的 ID 或名称
help-cmd-repo-labels-edit = 编辑标签
help-arg-repo-labels-edit-id = 要编辑的标签的 ID 或名称
help-arg-repo-labels-edit-name = 标签的新名称
help-arg-repo-labels-edit-color = 标签的新颜色
help-arg-repo-labels-edit-description = 标签的新描述。如果未提供参数，则打开编辑器
help-arg-repo-labels-edit-exclusive = 新的互斥状态
help-arg-repo-labels-edit-archived = 新的归档状态
help-cmd-repo-edit = 编辑仓库属性
help-arg-repo-edit-archived = 归档或取消归档
help-arg-repo-edit-default_branch = 设置默认分支
help-arg-repo-edit-description = 设置描述
help-arg-repo-edit-enable_prune = 镜像时移除过时的远程跟踪引用
help-arg-repo-edit-mirror_interval = 设置推送镜像的间隔。使用类似 8h30m0s 的字符串
help-arg-repo-edit-name = 设置仓库名称
help-arg-repo-edit-private = 设置此仓库的私有状态
help-arg-repo-edit-template = 设置此仓库是否为模板仓库
help-arg-repo-edit-website = 为此仓库的网站设置 URL
help-cmd-repo-units = 管理仓库的单元
help-cmd-repo-units-issues = 管理议题单元
help-arg-repo-units-issues-enable = 启用或禁用议题
help-cmd-repo-units-prs = 管理合并请求单元
help-arg-repo-units-prs-enable = 启用或禁用合并请求
help-arg-repo-units-prs-allow_fast_forward_only_merge = 允许仅快进合并
help-arg-repo-units-prs-allow_manual_merge = 允许手动合并
help-arg-repo-units-prs-allow_merge_commits = 允许合并提交
help-arg-repo-units-prs-allow_rebase = 允许变基合并
help-arg-repo-units-prs-allow_rebase_explicit = 允许使用显式合并提交进行变基合并
help-arg-repo-units-prs-allow_rebase_update = 允许通过变基更新 PR 分支
help-arg-repo-units-prs-allow_squash_merge = 允许压缩合并
help-arg-repo-units-prs-autodetect_manual_merge = 自动检测手动合并
help-arg-repo-units-prs-default_allow_maintainer_edit = 默认允许维护者编辑
help-arg-repo-units-prs-default_delete_branch_after_merge = 合并后默认删除分支
help-arg-repo-units-prs-default_merge_style = 默认合并方式
help-arg-repo-units-prs-default_update_style = 默认更新方式
help-arg-repo-units-prs-ignore_whitespace_conflicts = 忽略空白合并冲突
help-cmd-repo-units-actions = 管理操作单元
help-arg-repo-units-actions-enable = 启用或禁用操作
help-cmd-repo-units-wiki = 管理 Wiki 单元
help-arg-repo-units-wiki-enable = 启用或禁用 Wiki
help-arg-repo-units-wiki-branch = 设置 Wiki 使用的分支
help-arg-repo-units-wiki-external_url = 设置外部 Wiki 的 URL
help-arg-repo-units-wiki-external_url-long =
    设置外部 Wiki 的 URL

    如果未提供 URL，则禁用外部 Wiki。
help-arg-repo-units-wiki-globally_editable = 设置 Wiki 的全局可编辑状态
help-cmd-repo-units-packages = 管理软件包单元
help-arg-repo-units-packages-enable = 启用或禁用软件包注册表
help-cmd-repo-units-projects = 管理项目单元
help-arg-repo-units-projects-enable = 启用或禁用项目面板
help-cmd-repo-units-releases = 管理版本发布单元
help-arg-repo-units-releases-enable = 启用或禁用版本发布
help-cmd-user-search = 通过用户名搜索用户
help-arg-user-search-query = 要搜索的名称
help-cmd-user-view = 查看用户的个人资料页面
help-arg-user-view-user = 要查看的用户名称
help-arg-user-view-user-long =
    要查看的用户名称

    省略以查看您自己的页面。
help-cmd-user-browse = 在浏览器中打开用户的个人资料页面
help-arg-user-browse-user = 要在浏览器中打开的用户名称
help-arg-user-browse-user-long =
    要在浏览器中打开的用户名称

    省略以查看您自己的页面。
help-cmd-user-follow = 关注用户
help-arg-user-follow-user = 要关注的用户名称
help-cmd-user-unfollow = 取消关注用户
help-arg-user-unfollow-user = 要取消关注的用户名称
help-cmd-user-following = 列出用户关注的所有人
help-arg-user-following-user = 要列出其关注对象的用户名称
help-arg-user-following-user-long =
    要列出其关注对象的用户名称

    省略以查看您自己的关注列表。
help-cmd-user-followers = 列出用户的关注者
help-arg-user-followers-user = 要列出其关注者的用户名称
help-arg-user-followers-user-long =
    要列出其关注者的用户名称

    省略以查看您自己的关注者。
help-cmd-user-block = 屏蔽用户
help-arg-user-block-user = 要屏蔽的用户名称
help-cmd-user-unblock = 取消屏蔽用户
help-arg-user-unblock-user = 要取消屏蔽的用户名称
help-cmd-user-repos = 列出用户的仓库
help-arg-user-repos-user = 要列出其仓库的用户名称
help-arg-user-repos-user-long =
    要列出其仓库的用户名称

    省略以查看您自己的仓库。
help-arg-user-repos-starred = 列出已点赞仓库而非拥有的仓库
help-arg-user-repos-sort = 列表的排序方式
help-arg-user-repos-page = 要获取的仓库页码
help-cmd-user-orgs = 列出用户所属的组织
help-arg-user-orgs-user = 要查看其组织成员身份的用户名称
help-arg-user-orgs-user-long =
    要查看其组织成员身份的用户名称

    省略以查看您自己的组织。
help-cmd-user-activity = 列出用户的近期活动
help-arg-user-activity-user = 要查看其活动的用户名称
help-arg-user-activity-user-long =
    要查看其活动的用户名称

    省略以查看您自己的活动。
help-cmd-user-edit = 编辑您的用户设置
help-cmd-user-edit-bio = 设置您的个人简介
help-arg-user-edit-bio-content = 新的描述。省略此项将打开编辑器
help-cmd-user-edit-name = 设置您的全名
help-arg-user-edit-name-name = 新名称
help-arg-user-edit-name-unset = 从您的个人资料中移除姓名
help-cmd-user-edit-pronouns = 设置您的代词
help-arg-user-edit-pronouns-pronouns = 新的代词
help-arg-user-edit-pronouns-unset = 从您的个人资料中移除代词
help-cmd-user-edit-location = 设置您的位置
help-arg-user-edit-location-location = 新位置
help-arg-user-edit-location-unset = 从您的个人资料中移除位置
help-cmd-user-edit-activity = 设置您的活动可见性
help-arg-user-edit-activity-visibility = 您的活动的可见性
help-cmd-user-edit-email = 管理与您的账号关联的电子邮件地址
help-arg-user-edit-email-visibility = 设置您的电子邮件地址的可见性
help-arg-user-edit-email-add = 添加新的电子邮件地址
help-arg-user-edit-email-rm = 移除电子邮件地址
help-cmd-user-edit-website = 设置您的关联网站
help-arg-user-edit-website-url = 您的网站 URL
help-arg-user-edit-website-unset = 从您的个人资料中移除网站
help-cmd-user-key = 管理 SSH 密钥
help-cmd-user-key-list = 列出您的 SSH 密钥
help-arg-user-key-list-verbose = 显示每个密钥的详细信息
help-cmd-user-key-view = 查看 SSH 密钥
help-arg-user-key-view-id = 要查看的密钥 ID，如 `user key list` 中所示
help-cmd-user-key-delete = 删除 SSH 密钥
help-arg-user-key-delete-id = 要删除的密钥 ID，如 `user key list` 中所示
help-cmd-user-key-upload = 上传 SSH 密钥
help-arg-user-key-upload-keyfile = 密钥文件的路径，或 '-' 从标准输入读取。如果省略，将尝试猜测
help-arg-user-key-upload-title = 密钥的标题。如果省略，将尝试从文件内容猜测
help-arg-user-key-upload-force = 如果提供，将跳过对意外上传私钥的检查
help-arg-user-key-upload-read_only = 如果提供，新密钥将仅具有读访问权限
help-cmd-user-gpg = 管理 GPG 密钥
help-cmd-user-gpg-list = 列出您的 GPG 密钥
help-arg-user-gpg-list-verbose = 显示每个密钥的详细信息
help-cmd-user-gpg-view = 查看 GPG 密钥
help-arg-user-gpg-view-id = 要查看的 GPG 密钥 ID，如 `user gpg list` 中所示
help-cmd-user-gpg-upload = 上传 GPG 密钥
help-arg-user-gpg-upload-key = 要添加的密钥。这可以是 GPG CLI 识别的任何内容，例如与密钥关联的电子邮件或密钥 ID
help-arg-user-gpg-upload-no_verify = 跳过验证步骤。禁用此选项时，您只能添加与您的账号关联的电子邮件的密钥
help-cmd-user-gpg-verify = 验证 GPG 密钥
help-cmd-user-gpg-verify-long =
    验证 GPG 密钥

    您需要在本地安装待验证的密钥，以便用它签署一些数据。
    此命令需要安装 `gpg`。
help-arg-user-gpg-verify-id = 要验证的 GPG 密钥 ID，如 `user gpg list` 中所示
help-cmd-user-gpg-delete = 删除 GPG 密钥。这将取消验证使用该密钥签署的所有提交！
help-arg-user-gpg-delete-id = 要删除的 GPG 密钥 ID，如 `user gpg list` 中所示
help-arg-user-gpg-delete-force = 不要求确认
help-cmd-release-create = 创建新版本发布
help-arg-release-create-create_tag = 为此版本发布创建新的对应标签。默认为版本发布的名称
help-arg-release-create-tag = 要使用的现有标签
help-arg-release-create-tag-long =
    要使用的现有标签

    如果您需要为此版本发布创建新标签，请使用 `--create-tag`
help-arg-release-create-attach = 包含文件作为附件
help-arg-release-create-attach-long =
    包含文件作为附件

    `--attach=<FILE>` 将把附件名称设置为文件名
    `--attach=<FILE>:<ASSET>` 将使用提供的名称作为附件
help-arg-release-create-body = 版本发布正文
help-arg-release-create-body-long =
    版本发布正文

    使用此标志但不提供参数将打开编辑器。
help-cmd-release-edit = 编辑版本发布信息
help-arg-release-edit-tag = 此版本发布对应的标签
help-arg-release-edit-body = 版本发布正文
help-arg-release-edit-body-long =
    版本发布正文

    使用此标志但不提供参数将打开编辑器。
help-cmd-release-delete = 删除版本发布
help-cmd-release-list = 列出仓库上的所有版本发布
help-cmd-release-view = 查看版本发布信息
help-cmd-release-browse = 在浏览器中打开版本发布
help-cmd-release-asset = 对版本发布附件文件的命令
help-cmd-release-asset-create = 在版本发布上创建新附件
help-cmd-release-asset-delete = 从版本发布移除附件
help-cmd-release-asset-download = 下载附件文件
help-cmd-release-asset-download-long =
    下载附件文件

    使用 `source.zip` 或 `source.tar.gz` 下载仓库归档
help-cmd-tag-create = 创建新标签
help-arg-tag-create-body = 标签消息的文本
help-arg-tag-create-body-long =
    标签消息的文本

    使用此标志但不提供参数将打开编辑器。
help-cmd-tag-delete = 删除标签
help-cmd-tag-list = 列出仓库上的所有标签
help-cmd-tag-view = 查看标签信息
help-arg-version-check = 检查更新
help-arg-wiki-clone-ssh = 通过 SSH 而不是 HTTP(S) 克隆仓库
help-arg-wiki-clone-identity_file = 通过 SSH 克隆时要使用的 SSH 密钥文件
-bullet =
    { IS_MINIMAL() ->
        [yes] -
       *[no] •
    }
msg-repo_not_found = 找不到指定的仓库
help-cmd-issue-view-assignees = 列出分配给此议题的用户
msg-view-assignees-header = 分配给（{ $count } 名用户）：
msg-view-assignees-entry =
    { OPT($full_name) ->
       *[none] { -bullet } { $login }
        [some] { -bullet } { $full_name } { STYLE("dark-grey") }({ $login }){ STYLE("reset") }
    }
msg-view-assignees-empty = 没有人被分配。
help-cmd-issue-depend = 管理此议题所依赖的议题
help-cmd-issue-block = 管理此议题阻止的议题
help-cmd-depend-add = 添加一个或多个依赖
help-cmd-depend-remove = 移除一个或多个依赖
help-cmd-depend-list = 列出依赖
help-cmd-block-add = 添加一个或多个阻止关系
help-cmd-block-remove = 移除一个或多个阻止关系
help-cmd-block-list = 列出阻止项
help-arg-depend-add-target = 要作为依赖添加的一个或多个议题
help-arg-depend-remove-target = 要从依赖中移除的一个或多个议题
help-arg-block-remove-target = 要取消阻止的一个或多个议题
help-arg-issue-depend-add-issue = 要操作的议题
help-arg-issue-depend-remove-issue = 要操作的议题
help-arg-issue-depend-list-issue = 要列出其依赖的议题
help-arg-issue-block-add-issue = 要操作的议题
help-arg-issue-block-add-target = 此议题应阻止的一个或多个议题
help-arg-issue-block-remove-issue = 要操作的议题
help-arg-issue-block-list-issue = 要列出其阻止项的议题
msg-issue-depend-add-success = 已向 #{ $issue } 添加 { $count } 个依赖
msg-issue-depend-remove-success = 已从 #{ $issue } 移除 { $count } 个依赖
msg-issue-block-add-success = 已从 #{ $issue } 添加 { $count } 个阻止关系
msg-issue-block-remove-success = 已从 #{ $issue } 移除 { $count } 个阻止关系
msg-issue-dep-target-required = 至少需要一个目标议题
msg-issue-depend-no_repo_info = 无法确定要访问哪个仓库，请尝试在议题或目标参数中通过 `{ "{" }owner{ "}" }/{ "{" }repo{ "}" }#{ "{" }number{ "}" }` 指定
msg-pr-depend-no_repo_info = 无法确定要访问哪个仓库，请尝试使用 `--repo` 指定
msg-issue-depend-list-empty = 没有依赖。
msg-issue-block-list-empty = 没有阻止项。
msg-issue-depend-list-header = { STYLE("bold") }{ $owner }/{ $repo } 的依赖{ STYLE("reset") } { -dash } #{ $number }
msg-issue-block-list-header = { STYLE("bold") }被 { $owner }/{ $repo } 阻止的议题{ STYLE("reset") } { -dash } #{ $number }
msg-issue-dep-list-entry =
    { "  " }#{ $number } { STYLE("bold") }{ $title }{ STYLE("reset") } ({ $state ->
        [closed] 已关闭
        [merged] 已合并
        [draft] 草稿
       *[open] 打开
    })
help-cmd-pr-view-assignees = 列出分配给此合并请求的用户
help-cmd-pr-depend = 管理此合并请求所依赖的议题
help-cmd-pr-block = 管理此合并请求阻止的议题
help-arg-pr-depend-add-pr = 要操作的合并请求
help-arg-pr-depend-remove-pr = 要操作的合并请求
help-arg-pr-depend-list-pr = 要列出其依赖的合并请求
help-arg-pr-block-add-pr = 要操作的合并请求
help-arg-pr-block-add-target = 此合并请求应阻止的一个或多个议题
help-arg-pr-block-remove-pr = 要操作的合并请求
help-arg-pr-block-list-pr = 要列出其阻止项的合并请求
help-cmd-repo-star_status = 检查您当前的点赞状态
help-arg-repo-star_status-list = 列出所有已点赞的仓库，而不是检查状态
msg-repo-star-already_starred = 您已为此仓库点赞
msg-repo-unstar-already_unstarred = 您尚未为此仓库点赞
msg-repo-star_status-starred = 您已点赞 { $owner }/{ $repo }
msg-repo-star_status-unstarred = 您尚未点赞 { $owner }/{ $repo }
msg-repo-star_status-list-header = 您点赞了 { $count } 个仓库
msg-repo-star_status-list-repo = 已点赞 { $owner }/{ $repo }
help-arg-repo-edit-avatar = 要设置为仓库头像的图片路径
help-arg-repo-edit-unset_avatar = 移除仓库当前设置的头像
msg-repo-edit-avatar_file_not_found = { $path } 不存在。
msg-auth-login-oauth-login-open-fail = 由于错误，无法处理 OAuth 登录
msg-repo-watch-success = 您现在正在关注 { $owner }/{ $repo }
msg-repo-watch-already_subscribed = 您已关注此仓库
msg-repo-unwatch-already_unsubscribed = 您尚未关注此仓库
msg-repo-unwatch-success = 您不再关注 { $owner }/{ $repo }
msg-repo-watch_status-subscribed = 您已订阅 { $owner }/{ $repo }
msg-repo-watch_status-unsubscribed = 您尚未订阅 { $owner }/{ $repo }
msg-repo-watch_status-list-header = 您已订阅 { $count } 个仓库
msg-repo-watch_status-list-repo = 已订阅 { $owner }/{ $repo }
help-cmd-repo-watch = 订阅一个仓库
help-cmd-repo-unwatch = 取消订阅一个仓库
help-cmd-repo-watch_status = 检查您当前的关注状态
help-arg-repo-watch_status-list = 列出所有已关注的仓库，而不是检查状态
help-arg-cwd = 将工作目录设置为 <CWD>
msg-project-dir-not-found = 找不到 fj 的项目目录
msg-old-key-file-read =
    注意：正在从旧位置的密钥文件中读取。
        该位置已弃用。密钥文件将保存到新位置。
msg-key-file-not-found = 找不到密钥文件。正在创建新文件。
msg-save-migrated-key-file-fail =
    { STYLE("bold", "yellow") }无法将密钥文件迁移到新位置！
    请确保 fj 可以写入 { $path }。旧文件未被修改。{ STYLE("reset") }

# Not in fj
msg-release-asset-download-web_page = 警告：服务器返回的是网页而不是“{ $asset }”，可能是为了验证你不是机器人。保存的是该网页。请用浏览器下载该文件：

# fjerb's own: what fj's help leaves blank
own-help-host = 要访问的 Forgejo 站点，例如 codeberg.org
own-help-style = 输出的样式
own-help-cmd-repo = 仓库：创建、查看、克隆、修改和删除
own-help-repo-create-repo = 新仓库的名称，不含所有者：它归你所有。`org repo create` 为组织创建仓库
own-help-description = 用一行文字描述仓库
own-help-private = 只有获得访问权限的人才能看到
own-help-for = 用于此账户而非您自己的账户。仅限管理员
own-help-user-key-for = 此账户的密钥，而非您自己的
own-help-repo = 仓库，格式为 [HOST/]OWNER/NAME
own-help-repo-fork-name = 复刻的名称，默认与原仓库相同
own-help-repo-view-name = 仓库，格式为 [HOST/]OWNER/NAME
own-help-repo-readme-name = 仓库，格式为 [HOST/]OWNER/NAME
own-help-repo-clone-path = 目标目录，默认使用仓库的名称
own-help-repo-browse-name = 仓库，格式为 [HOST/]OWNER/NAME
own-help-cmd-issue = 议题
own-help-issue-edit-issue = 要编辑的议题
own-help-issue-edit-title-new_title = 新标题。省略时打开编辑器
own-help-issue-edit-body-new_body = 新正文。省略时打开编辑器
own-help-issue-edit-comment-idx = 第几条评论，从 0 开始计数
own-help-issue-edit-comment-new_body = 新正文。省略时打开编辑器
own-help-new_milestone = 里程碑的标题或编号
own-help-unset = 将其从里程碑中移除
own-help-query = 要搜索的词
own-help-labels = 仅限带有这些标签的，以逗号分隔
own-help-creator = 仅限由此用户创建的
own-help-assignee = 仅限指派给此用户的
own-help-wiki-page = 页面的名称
own-help-issue-view-comment-idx = 第几条评论，从 0 开始计数
own-help-issue-browse-id = 议题
own-help-cmd-pr = 合并请求
own-help-pr-create-body_file = 从中读取正文的文件；`-` 表示标准输入
own-help-pr = 合并请求，默认为当前分支的合并请求
own-help-cmd-milestone = 里程碑
own-help-cmd-wiki = 仓库的 Wiki
own-help-cmd-wiki-contents = 列出页面
own-help-cmd-wiki-view = 显示一个页面
own-help-cmd-wiki-clone = 克隆 Wiki（它本身是一个 git 仓库）
own-help-wiki-clone-path = 目标目录，默认为仓库名称加 `-wiki`
own-help-cmd-wiki-browse = 在浏览器中打开页面
own-help-cmd-actions = Forgejo Actions：任务、变量、密钥以及启动工作流
own-help-cmd-whoami = 显示登录的用户及其所在的站点
own-help-cmd-auth = 登录和退出
own-help-auth-logout-host = 要退出的站点，写法与 `auth list` 所示相同
own-help-cmd-release = 版本发布及其附件
own-help-release-name = 版本发布的名称，可以与其标签不同
own-help-release-create-branch = `--create-tag` 创建标签时所指向的分支或提交
own-help-release-create-draft = 暂不发布
own-help-release-create-prerelease = 标记为尚不适合生产环境
own-help-release-edit-rename = 新名称
own-help-release-delete-by_tag = 所给的名称是标签的名称
own-help-release-list-include_prerelease = 也包括预发布
own-help-release-list-include_draft = 也包括草稿
own-help-release-view-by_tag = 所给的名称是标签的名称
own-help-release-asset-release = 版本发布的名称
own-help-release-asset-create-path = 要附加的文件
own-help-release-asset-create-name = 附件的名称，默认使用文件名
own-help-release-asset-asset = 附件的名称
own-help-release-asset-download-output = 要写入的文件，默认为当前目录下的同名文件。该文件不得已存在
own-help-cmd-tag = 标签
own-help-tag-name = 标签的名称
own-help-tag-create-branch = 标签所指向的分支或提交，默认为默认分支
own-help-cmd-user = 用户，以及你自己的资料和密钥
own-help-page_number = 结果的第几页
own-help-cmd-org = 组织
own-help-cmd-org-team = 组织的团队
own-help-org-team-view-list_permissions = 同时显示团队的权限
own-help-org-team-edit-new_name = 新名称
own-help-cmd-org-team-repo = 团队可以访问的仓库
own-help-cmd-org-team-member = 团队的成员
own-help-cmd-org-label = 组织内所有仓库共用的标签
own-help-cmd-org-repo = 组织的仓库
own-help-org-repo-create-repo = 新仓库的名称
own-help-cmd-version = 显示版本
own-help-version-verbose = 同时显示构建方式以及向服务器表明的名称
own-help-cmd-completion = 输出让 shell 补全命令和选项的脚本
own-help-completion-bin_name = 启动程序所用的名称（如果不同）
own-help-release-browse-name = 版本发布的名称。省略时打开列出全部的页面
own-help-auth-use_ssh = 是否对该站点使用 SSH；省略时为是
own-help-release-edit-draft = 是否为草稿（只有对仓库有写入权限的人才能看到）
own-help-release-edit-prerelease = 是否为预发布，即尚不适合生产环境
own-help-completion-shell = 要为其生成脚本的 shell
own-help-repo-migrate-name = 新仓库的名称；如果所有者不是你，请在前面加上所有者
own-help-json = 以 JSON 输出 Forgejo 的回答，供脚本使用
own-help-cmd-api = 向 Forgejo 的 API 发送任意请求，包括这里没有对应命令的请求
own-help-api-path = 地址，例如 /repos/OWNER/NAME/branches，可带 ?query。{"{owner}"} 和 {"{repo}"} 会自动填入
own-help-api-method = GET、POST、PUT、PATCH、DELETE 或 HEAD。默认为 GET；有内容要发送时为 POST
own-help-api-field = KEY=VALUE：要发送的文本，放在请求正文中；使用 GET 时放在查询中。可重复
own-help-api-json_field = KEY=JSON：同上，用于非文本的值：数字、true、null、列表、对象。可重复
own-help-api-input = 作为请求正文发送的文件；- 表示标准输入
own-help-api-all = 列表的所有页，合并为一个
own-help-api-include = 同时输出回答的状态和头部
own-help-api-repo = {"{owner}"} 和 {"{repo}"} 所指的仓库，格式为 [HOST/]OWNER/NAME，而不是当前目录的仓库
own-help-cmd-runs = Actions 的运行：查看、阅读日志、重新运行
own-help-cmd-runs-list = 列出运行，最新的在前
own-help-runs-list-status = 仅限此状态的运行
own-help-runs-list-branch = 仅限此分支的运行
own-help-runs-list-workflow = 仅限此工作流的运行，用文件名表示，例如 ci.yml
own-help-runs-list-event = 仅限由此事件触发的运行，例如 push 或 pull_request
own-help-runs-list-commit = 仅限此提交的运行，请给出完整的哈希值
own-help-cmd-runs-view = 显示一次运行及其作业，并显示失败作业的步骤
own-help-run = 运行的编号。省略时：当前检出分支的最新运行；使用 --repo 时为该仓库的最新运行
own-help-run-number = 运行的编号
own-help-runs-view-steps = 显示所有作业的步骤
own-help-runs-view-wait = 等待运行结束。如果未成功，退出状态为 1
own-help-cmd-runs-logs = 输出一次运行中各作业的日志
own-help-runs-logs-job = 仅限此作业，用名称或 id 表示
own-help-runs-logs-failed = 仅限失败的作业
own-help-runs-logs-follow = 持续输出，直到作业结束。如果未成功，退出状态为 1
own-help-runs-logs-time = 保留每行开头的时间
own-help-cmd-runs-rerun = 重新运行。需要 Forgejo 17 或更高版本
own-help-runs-rerun-job = 仅限此作业及依赖它的作业，用名称或 id 表示
own-help-runs-rerun-failed = 仅限失败或已取消的作业，以及依赖它们的作业
own-help-cmd-runs-cancel = 停止尚未结束的运行
own-help-cmd-runs-delete = 删除已结束的运行及其日志
own-help-cmd-runs-browse = 在浏览器中打开一次运行
own-help-cmd-artifacts = 运行留下的文件
own-help-cmd-artifacts-list = 列出制品
own-help-artifacts-list-run = 仅限此编号的运行的制品
own-help-cmd-artifacts-download = 将制品下载为 ZIP 文件
own-help-artifact-name = 制品的名称。如有多个同名制品，则指最新的一个
own-help-artifact-run = 此编号的运行中的制品
own-help-artifacts-download-output = 要写入的文件。默认为制品的名称加上 .zip
own-help-cmd-artifacts-delete = 删除制品
msg-runs-none = 没有运行
msg-runs-none_on_branch = 分支 {$branch} 没有运行。请给出运行的编号，或查看 `fj actions runs list`
msg-runs-no_run = 没有编号为 {$number} 的运行
msg-runs-no_job = 此运行没有作业 {$job}。现有作业：{$jobs}
msg-runs-page_number = 第 {$page} 页，共 {$total} 页
msg-runs-by = 由 {$user} 触发
msg-runs-started = 开始于 {DATETIME($at, dateStyle: "medium", timeStyle: "short")}
msg-runs-needs_approval = 等待批准
msg-runs-no_log = {$job} 还没有日志
msg-runs-none_failed = 没有失败的作业
msg-runs-rerun = 已重新开始运行 {$number}
msg-runs-rerun_job = 已重新开始运行 {$number} 的作业 {$job}
msg-runs-rerun_none = 没有失败或已取消的作业
msg-runs-rerun_unknown = 此 Forgejo 不能重新运行：需要 17 或更高版本
msg-runs-cancelled = 已取消运行 {$number}
msg-runs-already_finished = 运行 {$number} 早已结束
msg-runs-deleted = 已删除运行 {$number}
msg-artifacts-none = 没有制品
msg-artifacts-no_such = 没有名为 {$name} 的制品
msg-artifacts-expired = 已过期
msg-artifacts-is_expired = 制品 {$name} 已过期：文件已不存在
msg-artifacts-name = 制品的名称不能用作文件名：请用 --output 指定要写入的文件
msg-artifacts-downloaded = 已将 {$name} 下载到 {$file}
msg-artifacts-deleted = 已删除制品 {$name}

own-help-cmd-pr-review-unrequest = 撤回审查请求
own-help-pr-review-unrequest-reviewers = 不再请求其审查的用户名
own-help-pr-review-unrequest-team = 不再请求其审查的团队名
own-help-cmd-pr-review-draft = 收集评论，稍后发送：`approve`、`request-changes` 或 `comment` 会全部发送。不带选项则显示
own-help-pr-review-draft-rm = 移除此 id 的评论
own-help-pr-review-draft-discard = 全部丢弃
own-help-cmd-pr-review-approve = 批准拉取请求
own-help-cmd-pr-review-request-changes = 说明合并前需要修改的内容
own-help-cmd-pr-review-comment = 审查拉取请求，但不批准也不要求修改
own-help-pr-review-body = 对整个拉取请求的评语

    使用此选项但不带参数时会打开编辑器。
own-help-pr-review-body-changes = 需要修改的内容

    省略时会打开编辑器，除非指定了 --body-file。
own-help-pr-review-body-comment = 对整个拉取请求的评语

    省略时会打开编辑器，除非指定了 --body-file 或 --line。
own-help-pr-review-body_file = 从文件读取评语，- 表示标准输入
own-help-pr-review-line = 评论某一行：PATH:LINE:TEXT。可多次使用

    LINE 是行号（如 12）或范围（如 12-15）。^12 表示修改前的第 12 行，用于被删除的行。该行必须出现在差异中。
own-help-cmd-pr-review-dismiss = 驳回审查，使其不再有效
own-help-pr-review-dismiss-review = 谁的审查：该用户最新的有效审查，或审查的 id
own-help-pr-review-dismiss-message = 原因
own-help-cmd-pr-review-undismiss = 使已驳回的审查重新有效
own-help-pr-review-undismiss-review = 谁的审查：该用户最新的已驳回审查，或审查的 id
own-help-cmd-pr-review-delete = 删除审查及其评论
own-help-pr-review-delete-review = 谁的审查：在此仅有一条审查的用户，或审查的 id
msg-pr-review-unrequest-success = 已撤回对 #{$number} 的审查请求
msg-pr-review-approve-success = 已批准 #{$number}{$comments ->
        [0] {""}
        *[other] ，含 {$comments} 条行评论
    }
msg-pr-review-request-changes-success = 已对 #{$number} 要求修改{$comments ->
        [0] {""}
        *[other] ，含 {$comments} 条行评论
    }
msg-pr-review-comment-success = 已审查 #{$number}{$comments ->
        [0] {""}
        *[other] ，含 {$comments} 条行评论
    }
msg-pr-review-draft-saved = 尚未发送：您对 #{$number} 的审查{$comments ->
        [0] {""}
        *[other] ，含 {$comments} 条行评论
    }
msg-pr-review-draft-none = 您没有对 #{$number} 的未发送审查
msg-pr-review-draft-no_comment = 您的未发送审查中没有评论 {$id}。现有：{$ids}
msg-pr-review-draft-removed = 已移除评论 {$id}
msg-pr-review-draft-discarded = 已丢弃您对 #{$number} 的未发送审查
msg-pr-review-no_text = 审查没有内容，未发送
msg-pr-review-bad_line = 格式不是 PATH:LINE:TEXT：{$line}
msg-pr-review-no_file = 此拉取请求未修改 {$path}。修改的文件：{$files}
msg-pr-review-no_such_line = {$side ->
        [old] 差异中没有 {$path} 修改前的第 {$line} 行。包含的行：{$lines}
        *[new] 差异中没有 {$path} 的第 {$line} 行。包含的行：{$lines}
    }
msg-pr-review-none_of = {$who} 在 #{$number} 上没有审查
msg-pr-review-nothing_to_dismiss = {$who} 在此没有可驳回的审查
msg-pr-review-nothing_dismissed = {$who} 在此没有已驳回的审查
msg-pr-review-several = {$who} 在此有多条审查。请给出其中一条的 id：{$reviews}
msg-pr-review-state = {$state ->
        [APPROVED] 已批准
        [REQUEST_CHANGES] 要求修改
        [PENDING] 未发送
        *[other] 评论
    }
msg-pr-review-dismissed = 已驳回 {$who} 对 #{$number} 的审查
msg-pr-review-undismissed = {$who} 对 #{$number} 的审查重新有效
msg-pr-review-deleted = 已删除 {$who} 对 #{$number} 的审查

own-help-pr-create-push = 先推送分支。从未推送过的分支总会先推送
own-help-pr-create-update = 若此分支已有打开的拉取请求，则修改其标题和正文，而不新建
own-help-cmd-pr-overview = 显示打开的拉取请求及其检查、审查和可否合并
own-help-pr-overview-base = 仅显示合并到此分支的
own-help-pr-checkout-track = 使用拉取请求中的分支名，并让 git pull 和 git push 指向该分支
own-help-cmd-pr-update = 在服务器上将目标分支的新内容并入拉取请求的分支
own-help-pr-update-rebase = 变基，而不是合并目标分支
own-help-cmd-pr-reopen = 重新打开已关闭的拉取请求
own-help-cmd-issue-reopen = 重新打开已关闭的议题
own-help-issue-reopen-issue = 要重新打开的议题
own-help-reopen-with_msg = 重新打开之前留下的评论
own-help-pr-merge-auto = 目标分支要求的检查通过后合并。如果没有要求任何检查，第一个检查通过后就会合并
own-help-pr-merge-cancel_auto = 撤回之前的 --auto
own-help-pr-merge-head_commit = 仅当这仍是拉取请求的最后一个提交时才合并（完整哈希）
msg-reopen-success = 已重新打开 #{$number}："{$title}"
msg-pr-create-pushed = 已将 {$branch} 推送到 {$remote}
msg-pr-create-is_base = {$branch} 是拉取请求的目标分支。请先为你的提交新建分支
msg-pr-create-ahead = 有 {$commits} 个提交尚未推送：使用 --push 将其全部纳入拉取请求
msg-pr-create-exists = 此分支已有打开的拉取请求：#{$number}。使用 --update 可修改其标题和正文
msg-pr-create-updated = 已更新 #{$number}："{$title}"
msg-pr-create-ask_title = 标题：{""}
msg-pr-create-ask_title_guess = 标题 [{$guess}]：{""}
msg-pr-checkout-no_branch = 此拉取请求的分支已不存在，或从未有过。不使用 --track 仍可检出
msg-pr-checkout-diverged = 你的分支 {$branch} 含有拉取请求中没有的提交。请先推送，或用 --branch-name 指定其他名称
msg-pr-merge-scheduled = 检查通过后将合并 #{$number}
msg-pr-merge-auto_first = {$branch} 没有要求任何检查：第一个检查通过后 Forgejo 就会合并，即使其他检查仍在运行或失败。可在分支保护中设置要求
msg-pr-merge-cancelled = #{$number} 不再自动合并
msg-pr-merge-not_scheduled = #{$number} 没有设置自动合并
msg-pr-update-success = {$head} 现已包含 {$base} 的全部内容
msg-pr-update-nothing = {$head} 原本就包含 {$base} 的全部内容
msg-pr-overview-none = 没有打开的拉取请求
msg-pr-overview-draft = 草稿
msg-pr-overview-no_checks = 无检查
msg-pr-overview-passing = 检查通过
msg-pr-overview-running = {$checks} 项检查进行中
msg-pr-overview-failing = {$checks} 项检查失败
msg-pr-overview-approved = {$reviews} 人批准
msg-pr-overview-changes = {$reviews} 人要求修改
msg-pr-overview-asked = 等待 {$reviews} 人审查
msg-pr-overview-not_mergeable = 无法合并

## dashboard
own-help-cmd-dashboard = 显示所有仓库中等待您处理的事项：审查、您的拉取请求、失败的检查、工单
own-help-dashboard-owner = 仅此用户或组织的仓库
msg-dashboard-reviews = 等待您审查
msg-dashboard-failing = 主分支检查失败
msg-dashboard-pulls = 您的拉取请求
msg-dashboard-issues = 指派给您的工单
msg-dashboard-more = … 还有 {$count} 个
msg-dashboard-due = 截止 {DATETIME($at, dateStyle: "medium")}
msg-dashboard-notifications = {$count} 条新通知：参见 `fj notifications list`
msg-dashboard-refused = 已略过：{$reason}
msg-dashboard-nothing = 没有等待您处理的事项

## notifications
own-help-cmd-notifications = 您关注的工单、拉取请求和仓库中发生的事
own-help-cmd-notifications-list = 列出新通知和已置顶的通知
own-help-cmd-notifications-count = 输出新通知的数量
own-help-cmd-notifications-view = 显示一条通知及其最新评论
own-help-cmd-notifications-browse = 在浏览器中打开一条通知，或打开通知页面
own-help-cmd-notifications-read = 标记为已读
own-help-cmd-notifications-unread = 重新标记为未读
own-help-cmd-notifications-pin = 置顶：在标记为已读之前一直留在列表中
own-help-notifications-id = 列表中标题前的编号
own-help-notifications-ids = 列表中标题前的编号
own-help-notifications-browse-id = 列表中标题前的编号；不给出则打开通知页面
own-help-notifications-repo = 仅此仓库的通知，格式为 [HOST/]OWNER/NAME
own-help-notifications-list-all = 也包括已读的通知
own-help-notifications-list-type = 仅此类通知
own-help-notifications-read-all = 所有新通知。已置顶的保持置顶
msg-notifications-none = 没有通知
msg-notifications-none_new = 没有新通知
msg-notifications-which = 哪些通知？请给出编号，或使用 --all
msg-notifications-kind = {$kind ->
    [Issue] 工单
    [Pull] 拉取请求
    [Commit] 提交
   *[other] 仓库
}
msg-notifications-is_read = 已读
msg-notifications-is_pinned = 已置顶
msg-notifications-at = {DATETIME($at, dateStyle: "medium", timeStyle: "short")}
msg-notifications-read = 已将 {$id} 标记为已读：{$title}
msg-notifications-unread = 已将 {$id} 标记为未读：{$title}
msg-notifications-pinned = 已置顶 {$id}：{$title}
msg-notifications-read_all = {$count ->
    [0] 没有新通知
   *[other] 已将 {$count} 条通知标记为已读
}

## what fj issue lacks
own-help-issue-any = 工单或拉取请求，格式为 [[HOST/]OWNER/NAME]#NUMBER
own-help-issue-comment-idx = 改为针对评论：其在 `issue view ISSUE comments` 中的位置，从 0 开始
own-help-yes = 不先询问
own-help-cmd-issue-delete = 永久删除工单、拉取请求或评论
own-help-cmd-issue-pin = 将工单置顶
own-help-cmd-issue-unpin = 取消置顶
own-help-issue-pin-position = 置顶的位置，从 1 开始。已置顶的工单会移到该位置
own-help-cmd-issue-pinned = 按顺序显示置顶的工单
own-help-cmd-issue-lock = 只允许有写权限的人评论（需要 Forgejo 17 或更高版本）
own-help-issue-lock-reason = 所有人可见的原因：Spam、Off-topic、Too heated、Resolved，或自行填写
own-help-cmd-issue-unlock = 重新允许所有人评论（需要 Forgejo 17 或更高版本）
own-help-cmd-issue-attach = 为工单或评论添加附件
own-help-issue-attach-files = 文件
own-help-cmd-issue-attachments = 管理工单或评论的附件
own-help-cmd-issue-attachments-list = 显示附件
own-help-cmd-issue-attachments-rename = 重命名附件
own-help-cmd-issue-attachments-delete = 永久删除附件
own-help-issue-attachments-name = 附件的名称；若有多个同名附件，则为其 id
own-help-issue-attachments-new_name = 新名称
own-help-cmd-issue-react = 添加表情回应，并显示所有回应
own-help-issue-react-reaction = +1、-1、laugh、hooray、confused、heart、rocket 或 eyes，或直接使用表情符号。不给出则仅显示。-1 之前请加 `--`
own-help-issue-react-rm = 撤回您的回应
own-help-cmd-issue-due = 显示或设置截止日期
own-help-issue-due-date = 日期，格式为 YYYY-MM-DD。不给出则显示当前设置
own-help-cmd-issue-label = 一次更改多个工单的标签
own-help-issue-label-issues = 工单和拉取请求，格式均为 [[HOST/]OWNER/NAME]#NUMBER
own-help-cmd-issue-subscribe = 接收工单的通知
own-help-cmd-issue-unsubscribe = 不再接收工单的通知
own-help-issue-subscribe-user = 为其他用户而不是您自己操作，仅限服务器管理员
own-help-cmd-issue-subscribers = 显示订阅了工单的用户。参与工单或关注仓库的用户也会收到通知
own-help-cmd-issue-timeline = 显示工单发生的所有事
own-help-cmd-issue-time = 记录工单花费的时间
own-help-cmd-issue-time-list = 显示工单花费的时间
own-help-cmd-issue-time-add = 为工单添加花费的时间
own-help-issue-time-duration = 时长，例如 1h30m、45m 或 2d
own-help-cmd-issue-time-delete = 删除一条记录
own-help-issue-time-id = `issue time list` 中记录前的编号
own-help-cmd-issue-time-start = 启动计时器
own-help-cmd-issue-time-stop = 停止计时器并将时间计入工单
own-help-cmd-issue-time-cancel = 停止计时器并舍弃时间
own-help-cmd-issue-time-running = 显示正在运行的计时器
own-help-issue-search-everywhere = 在您可见的所有仓库中搜索
own-help-issue-search-unassigned = 仅未指派的工单
own-help-issue-search-unblocked = 仅未被任何开启的工单阻塞的工单（见 `issue depend`）
msg-bad_date = 不是有效日期，例如 2027-01-31
msg-issue-labelled = 已更改 {$issue} 的标签
msg-issue-delete-confirm = 删除 {$issue}“{$title}”及其所有评论？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-issue-delete-confirm_comment = 删除 {$issue} 的评论 {$comment}？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-issue-delete-cancelled = 未删除。使用 --yes 可跳过询问
msg-issue-delete-success = 已删除 {$issue}
msg-issue-delete-comment_success = 已删除 {$issue} 的评论 {$comment}
msg-issue-pinned = 已置顶 {$issue}
msg-issue-unpinned = 已取消置顶 {$issue}
msg-issue-pinned_at = 已将 {$issue} 置顶于位置 {$position}
msg-issue-pin-places = 只有位置 1 到 {$last}
msg-issue-pinned-none = 没有置顶的工单
msg-issue-locked = 已锁定 {$issue}
msg-issue-unlocked = 已解锁 {$issue}
msg-issue-lock-already = {$issue} 已经被锁定
msg-issue-lock-not = {$issue} 没有被锁定
msg-issue-lock-unknown = 此 Forgejo 无法通过 API 锁定工单：需要 17 或更高版本
msg-issue-attached = 已添加附件 {$name}：{$url}
msg-issue-attachments-none = 没有附件
msg-issue-attachments-no_such = 没有名为 {$name} 的附件
msg-issue-attachments-several = 有多个名为 {$name} 的附件。请使用其中一个的 id：{$ids}
msg-issue-attachments-renamed = {$old} 已重命名为 {$name}
msg-issue-attachments-deleted = 已删除 {$name}
msg-issue-reactions-none = {$issue} 没有表情回应
msg-issue-due = {$issue} 的截止日期是 {DATETIME($at, dateStyle: "medium")}
msg-issue-due-none = {$issue} 没有截止日期
msg-issue-due-set = {$issue} 的截止日期已设为 {DATETIME($at, dateStyle: "medium")}
msg-issue-due-unset = 已移除 {$issue} 的截止日期
msg-issue-subscribed = 您将收到 {$issue} 的通知
msg-issue-unsubscribed = 您将不再收到 {$issue} 的通知
msg-issue-subscribed_user = {$user} 将收到 {$issue} 的通知
msg-issue-unsubscribed_user = {$user} 将不再收到 {$issue} 的通知
msg-issue-subscribers-none = 没有人订阅 {$issue}
msg-issue-search-none = 没有工单
msg-issue-time-none = {$issue} 还没有花费时间
msg-issue-time-none_running = 没有正在运行的计时器
msg-issue-time-total = 总计 {$time}
msg-issue-time-added = 已为 {$issue} 添加 {$time}
msg-issue-time-deleted = 已删除 {$issue} 的记录 {$id}
msg-issue-time-started = {$issue} 的计时器正在运行
msg-issue-time-stopped = 已停止计时器并将时间计入 {$issue}
msg-issue-time-cancelled = 已停止 {$issue} 的计时器，未计入时间
msg-issue-time-bad_duration = {$text} 不是有效时长。请写成 1h30m、45m 或 2d
msg-issue-timeline-none = 还没有发生任何事
msg-issue-timeline-title = 将标题从“{$old}”改为“{$new}”
msg-issue-timeline-label = 添加了标签 {$label}
msg-issue-timeline-unlabel = 移除了标签 {$label}
msg-issue-timeline-milestone = 加入了里程碑 {$milestone}
msg-issue-timeline-no_milestone = 移出了里程碑 {$milestone}
msg-issue-timeline-assign = 指派了 {$user}
msg-issue-timeline-unassign = 取消指派了 {$user}
msg-issue-timeline-did = {$type ->
    [comment] 发表了评论
    [close] 关闭了它
    [reopen] 重新打开了它
    [issue_ref] 提及了它，见
    [pull_ref] 提及了它，见
    [comment_ref] 在评论中提及了它，见
    [commit_ref] 在提交中提及了它
    [start_tracking] 启动了计时器
    [stop_tracking] 处理了它
    [cancel_tracking] 取消了计时器
    [add_time_manual] 添加了时间
    [delete_time_manual] 删除了时间
    [added_deadline] 设置了截止日期
    [modified_deadline] 更改了截止日期
    [removed_deadline] 移除了截止日期
    [add_dependency] 使其依赖于
    [remove_dependency] 使其不再依赖于
    [review] 进行了审查
    [code] 评论了代码
    [review_request] 请求了审查
    [dismiss_review] 驳回了审查
    [lock] 锁定了它
    [unlock] 解锁了它
    [pin] 置顶了它
    [unpin] 取消了置顶
    [change_target_branch] 更改了目标分支
    [delete_branch] 删除了分支
    [change_issue_ref] 更改了所属分支
    [merge_pull] 合并了它
    [pull_push] 推送了提交
    [pull_scheduled_merge] 安排了合并
    [pull_cancel_scheduled_merge] 取消了安排的合并
   *[other] {$type}
}

## branches, and what fj repo lacks
own-help-branch-name = 分支名称
own-help-branch-rule = 分支，或 release/* 这样的模式
own-help-cmd-branch-list = 列出分支
own-help-branch-from = 起点分支、标签或提交。不给出则为默认分支
own-help-cmd-branch-create = 在服务器上创建分支
own-help-cmd-branch-delete = 删除服务器上的分支
own-help-branch-new_name = 新名称
own-help-cmd-branch-rename = 重命名服务器上的分支
own-help-cmd-branch-protections = 显示分支的保护规则
own-help-branch-approvals = 拉取请求所需的批准数
own-help-branch-check = 必须通过的检查的名称，可多次给出
own-help-branch-push = 有写权限的人也可以推送
own-help-branch-push_user = 仅此用户可以推送，可多次给出
own-help-branch-merge_user = 仅此用户可以合并，可多次给出
own-help-branch-signed = 提交必须签名
own-help-branch-block_rejected = 要求更改的审查会阻止合并
own-help-branch-dismiss_stale = 新提交会使批准失效
own-help-branch-up_to_date = 拉取请求必须包含该分支的全部内容
own-help-branch-admins = 规则同样适用于管理员
own-help-cmd-branch-protect = 保护分支，或更改其保护规则
own-help-cmd-branch-unprotect = 取消保护
own-help-cmd-branch = 服务器上的分支及其保护
own-help-tag-pattern = 例如 v*
own-help-tag-user = 允许的用户，可多次给出
own-help-tag-team = 允许的团队，可多次给出
own-help-cmd-tag-protect = 仅允许部分用户创建符合模式的标签
own-help-cmd-tag-protections = 显示受保护的标签
own-help-tag-id = `tag protections` 中模式前的编号
own-help-cmd-tag-unprotect = 取消保护
own-help-repo-collaborators-users = 用户
own-help-cmd-repo-collaborators-list = 列出协作者及其权限
own-help-repo-collaborators-permission = 权限
own-help-cmd-repo-collaborators-add = 授予访问权限或更改权限
own-help-cmd-repo-collaborators-remove = 取消访问权限
own-help-cmd-repo-collaborators = 谁可以参与仓库
own-help-repo-teams-teams = 团队名称
own-help-cmd-repo-teams-list = 列出团队
own-help-cmd-repo-teams-add = 授予团队访问权限
own-help-cmd-repo-teams-remove = 取消访问权限
own-help-cmd-repo-teams = 组织的哪些团队可以参与仓库
own-help-cmd-repo-keys-list = 列出密钥
own-help-repo-keys-title = 用途
own-help-repo-keys-file = 公钥文件，或 - 表示标准输入
own-help-repo-keys-write = 也允许推送
own-help-cmd-repo-keys-add = 添加密钥
own-help-repo-keys-id = 列表中密钥前的编号
own-help-cmd-repo-keys-delete = 删除密钥
own-help-cmd-repo-keys = 部署密钥：仅用于此仓库的 SSH 密钥
own-help-repo-hooks-id = 列表中 Webhook 前的编号
own-help-cmd-repo-hooks-list = 列出 Webhook
own-help-repo-hooks-url = 目标地址
own-help-repo-hooks-event = 通知的事件，例如 push、create、issues、pull_request 或 release，可多次给出。默认为 push
own-help-repo-hooks-type = 接收方的格式
own-help-repo-hooks-secret = 用于签名消息的密钥
own-help-repo-hooks-authorization = 要发送的 Authorization 头
own-help-repo-hooks-branch = 仅限符合此模式的分支
own-help-repo-hooks-form = 发送表单而不是 JSON
own-help-cmd-repo-hooks-add = 添加 Webhook
own-help-cmd-repo-hooks-delete = 删除 Webhook
own-help-cmd-repo-hooks-test = 发送测试消息
own-help-cmd-repo-hooks = Webhook：Forgejo 会通知的地址
own-help-repo-topics-topics = 主题
own-help-cmd-repo-topics-list = 列出主题
own-help-cmd-repo-topics-add = 添加主题
own-help-cmd-repo-topics-remove = 移除主题
own-help-cmd-repo-topics = 主题：用于查找仓库的关键词
own-help-cmd-repo-mirrors-list = 列出推送到的仓库
own-help-repo-mirrors-url = 另一个仓库的地址
own-help-repo-mirrors-interval = 频率，例如 8h0m0s
own-help-repo-mirrors-on_commit = 每次推送时也同步
own-help-repo-mirrors-branch = 仅限符合此模式的分支
own-help-repo-mirrors-user = 该处的用户名
own-help-repo-mirrors-password_file = 存有密码或令牌的文件，或 - 表示标准输入
own-help-repo-mirrors-ssh = 使用 SSH，并显示其密钥
own-help-cmd-repo-mirrors-add = 今后将此仓库推送到另一个仓库
own-help-repo-mirrors-name = 列表中的名称
own-help-cmd-repo-mirrors-delete = 停止推送到某个仓库
own-help-cmd-repo-mirrors-sync = 立即推送到所有副本
own-help-cmd-repo-mirrors-pull = 如果此仓库本身是副本，则获取更新
own-help-cmd-repo-mirrors = 仓库在其他服务器上的副本
own-help-repo-branch = 分支。不给出则为默认分支
own-help-cmd-repo-sync = 将上游的更新同步到派生仓库
own-help-repo-new_owner = 接收的用户或组织
own-help-cmd-repo-transfer = 将仓库转让给他人
own-help-cmd-repo-accept-transfer = 接受转让给您的仓库
own-help-cmd-repo-reject-transfer = 拒绝转让给您的仓库
own-help-repo-template = 模板，格式为 [HOST/]OWNER/NAME
own-help-repo-new = 新仓库，格式为 [OWNER/]NAME
own-help-cmd-repo-generate = 从模板创建仓库
own-help-repo-commits_from = 起点分支、标签或提交
own-help-repo-commits_path = 仅更改了此文件或文件夹的提交
own-help-cmd-repo-commits = 列出提交，最新的在前
own-help-repo-path = 文件或文件夹。不给出则为根目录
own-help-repo-ref = 分支、标签或提交。不给出则为默认分支
own-help-cmd-repo-files = 输出文件内容，或列出文件夹
own-help-cmd-repo-stargazers = 列出为仓库加星的用户
own-help-cmd-repo-forks = 列出派生仓库
msg-not_confirmed = 未作更改。使用 --yes 可跳过询问
msg-branch-none = 没有分支
msg-branch-protected = 受保护
msg-branch-created = 已创建分支 {$branch}
msg-branch-deleted = 已删除分支 {$branch}
msg-branch-renamed = 已将分支 {$branch} 重命名为 {$name}
msg-branch-no_such = 没有分支 {$branch}
msg-branch-protections-none = 没有受保护的分支
msg-branch-protect-done = {$branch} 已受保护：
msg-branch-unprotected = 已取消对 {$branch} 的保护
msg-branch-rule-all_checks = 所有检查必须通过
msg-branch-rule-checks = 必须通过的检查：{$checks}
msg-branch-rule-no_push = 仅限拉取请求
msg-branch-rule-push = 有写权限者可推送
msg-branch-rule-push_by = 可推送：{$names}
msg-branch-rule-merge_by = 可合并：{$names}
msg-branch-rule-signed = 仅限签名提交
msg-branch-rule-rejected = 要求更改的审查会阻止合并
msg-branch-rule-stale = 新提交会使批准失效
msg-branch-rule-outdated = 拉取请求必须是最新的
msg-branch-rule-admins = 同样适用于管理员
msg-tag-protections-none = 没有受保护的标签
msg-tag-protect-who = 谁可以创建？请用 --user 或 --team 指定
msg-tag-protect-done = {$pattern} 类标签已受保护：
msg-tag-protect-nobody = 任何人都不能创建
msg-tag-protect-only = 仅限 {$names}
msg-tag-unprotected = 已移除保护 {$id}
msg-collaborators-none = 没有协作者
msg-collaborators-added = {$user} 现在拥有 {$repo} 的 {$permission} 权限
msg-collaborators-removed = {$name} 不再拥有 {$repo} 的访问权限
msg-repo-teams-none = 没有团队
msg-repo-teams-added = 团队 {$name} 现在可以参与 {$repo}
msg-repo-teams-removed = 团队 {$name} 不再参与 {$repo}
msg-deploy-keys-none = 没有部署密钥
msg-deploy-keys-read = 只读
msg-deploy-keys-write = 可读写
msg-deploy-keys-deleted = 已删除部署密钥 {$id}
msg-hooks-none = 没有 Webhook
msg-hooks-off = 已停用
msg-hooks-deleted = 已删除 Webhook {$id}
msg-hooks-tested = 已向 Webhook {$id} 发送测试消息
msg-hooks-unknown_event = Forgejo 不认识事件 {$event}
msg-topics-none = 没有主题
msg-topics-added = 已为 {$repo} 添加主题 {$name}
msg-topics-removed = 已从 {$repo} 移除主题 {$name}
msg-mirrors-none = 没有推送到任何地方
msg-mirrors-on_commit = 以及每次推送时
msg-mirrors-deleted = 已停止推送到 {$name}
msg-mirrors-syncing = Forgejo 正在推送到所有副本
msg-mirrors-pulling = Forgejo 正在获取更新
msg-sync-nothing = {$branch} 已包含上游的全部内容
msg-sync-diverged = {$branch} 有自己的提交，Forgejo 无法同步。请用 git 合并上游
msg-transfer-done = {$repo} 现在属于 {$owner}
msg-transfer-asked = 已请求 {$owner} 接收 {$repo}
msg-transfer-accepted = 您现在拥有 {$repo}
msg-transfer-rejected = 已拒绝 {$repo}
msg-generate-done = 已创建 {$repo}：{$url}
msg-commits-none = 没有提交
msg-files-none = 其中没有内容
msg-stargazers-none = 还没有人加星
msg-forks-none = 没有派生仓库
msg-branch-delete-confirm = 删除 {$repo} 的分支 {$branch}？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-transfer-confirm = 将 {$repo} 转让给 {$owner}？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-branch-rule-approvals = 需要 {$count} 个批准
msg-sync-done = 已将 {$count} 个提交同步到 {$branch}

## runners, checks, and what fj release lacks
own-help-actions-scope-org = 改为此组织的
own-help-actions-scope-mine = 改为您自己的，适用于您的所有仓库
own-help-cmd-actions-runners-list = 列出运行器
own-help-actions-runners-all = 同时列出可为其工作的组织及整个站点的运行器
own-help-cmd-actions-runners-jobs = 列出等待运行器的作业及其原因，以及正在运行的作业
own-help-actions-runners-labels = 仅列出具有这些标签的运行器能执行的作业，例如 docker,arm64
own-help-actions-runners-name = 名称
own-help-actions-runners-description = 用途
own-help-actions-runners-ephemeral = 仅执行一个作业，之后移除
own-help-cmd-actions-runners-add = 新建运行器，并输出其登录所需信息
own-help-actions-runners-id = 列表中名称前的编号
own-help-cmd-actions-runners-delete = 删除运行器
own-help-cmd-actions-runners = 运行器：执行 Actions 作业的程序
own-help-release-more-release = 发行版名称。不给出则为最新版
own-help-cmd-release-latest = 显示最新的正式发行版
own-help-release-more-pattern = 仅名称匹配的文件，可用 * 和 ?，例如 *.tar.gz，可多次给出
own-help-release-more-dir = 存放的文件夹
own-help-release-more-force = 覆盖已有文件
own-help-cmd-release-download = 下载发行版的全部或部分附件
own-help-release-more-replace_name = 发行版名称
own-help-release-more-files = 文件
own-help-cmd-release-replace = 为发行版添加附件，替换同名文件
own-help-release-more-new_name = 新名称
own-help-cmd-release-asset-rename = 重命名附件
own-help-repo-checks-ref = 分支、标签或提交。不给出则为默认分支
own-help-cmd-repo-checks = 显示提交的检查
own-help-repo-checks-set_ref = 分支、标签或提交
own-help-repo-checks-context = 检查名称
own-help-repo-checks-state = 结果
own-help-repo-checks-description = 简短说明
own-help-repo-checks-url = 详情地址
own-help-cmd-repo-set-check = 为提交报告您自己的检查
msg-runners-none = 没有运行器
msg-runners-no_jobs = 没有等待或正在运行的作业
msg-runners-added = 已新建运行器 {$name}。请将以下内容写入其配置；令牌不会再次显示：
msg-runners-deleted = 已删除运行器 {$id}
msg-release-download-none = 此发行版没有匹配的文件
msg-release-download-exists = {$file} 已存在。使用 --force 覆盖
msg-release-replaced = 已替换 {$name}
msg-release-attached = 已添加附件 {$name}
msg-release-renamed = 已将 {$old} 重命名为 {$name}
msg-checks-none = 没有检查
msg-checks-set = 已为 {$commit} 报告 {$context}
msg-runners-state = {$state ->
    [offline] 离线
    [idle] 空闲
    [active] 工作中
   *[other] {$state}
}
msg-runners-job = {$state ->
    [running] 正在运行
    [none] 没有合适的运行器
    [offline] 合适的运行器均离线
    [active] 合适的运行器正忙
    [idle] 有空闲的运行器
    [waiting] 等待中
   *[other] {$state}
}

## packages, and what fj wiki, org and user lack
own-help-wiki-body = Markdown 内容。不给出则打开编辑器
own-help-wiki-body_file = 内容所在文件，或 - 表示标准输入
own-help-wiki-message = 提交信息
own-help-wiki-title = 标题
own-help-cmd-wiki-create = 创建页面
own-help-wiki-new_title = 新标题。单独使用时仅更改标题
own-help-cmd-wiki-edit = 更改页面或其标题
own-help-cmd-wiki-delete = 删除页面
own-help-cmd-wiki-revisions = 列出页面的更改
own-help-org-more-org = 组织
own-help-org-more-file = 图片：PNG、JPEG、GIF 或 WebP
own-help-org-more-new_name = 新名称
own-help-cmd-org-rename = 重命名组织
own-help-cmd-org-delete = 删除组织。组织不能有仓库
own-help-org-more-user = 用户
own-help-cmd-org-remove-member = 将用户移出组织的所有团队
own-help-cmd-org-avatar = 设置或移除组织头像
own-help-cmd-user-blocked = 列出您屏蔽的用户
own-help-cmd-org-block = 在组织中屏蔽用户
own-help-cmd-org-unblock = 取消屏蔽用户
own-help-cmd-org-blocked = 列出组织屏蔽的用户
own-help-cmd-user-avatar = 设置或移除您的头像
own-help-package-type = 类型，例如 generic、container、npm 或 debian
own-help-package-name = 名称
own-help-package-version = 版本
own-help-package-owner = 所属用户或组织。不给出则为您自己
own-help-package-query = 仅名称包含此内容的
own-help-package-of_type = 仅此类型
own-help-cmd-package-list = 列出软件包
own-help-cmd-package-view = 显示某个版本及其文件
own-help-cmd-package-delete = 删除某个版本
own-help-package-repo_name = 仓库名称
own-help-cmd-package-link = 关联到同一所有者的仓库
own-help-cmd-package-unlink = 取消与仓库的关联
own-help-cmd-package = 软件包：发布到注册表的内容
msg-wiki-created = 已创建页面 {$page}
msg-wiki-edited = 已更改页面 {$page}
msg-wiki-deleted = 已删除页面 {$page}
msg-wiki-no_page = Wiki 中没有页面 {$page}
msg-org-deleted = 已删除 {$org}
msg-org-renamed = 已将 {$org} 重命名为 {$name}
msg-org-member-removed = {$user} 不再是 {$org} 的成员
msg-avatar-set = 已更改头像
msg-avatar-unset = 已移除头像
msg-avatar-which = 哪张图片？请给出文件，或使用 --unset
msg-user-blocked-none = 您没有屏蔽任何人
msg-org-blocked-none = {$org} 没有屏蔽任何人
msg-package-none = {$owner} 没有匹配的软件包
msg-package-deleted = 已删除 {$package} {$version}
msg-package-linked = {$package} 已关联到 {$repo}
msg-package-unlinked = {$package} 已取消与仓库的关联
msg-wiki-delete-confirm = 删除页面 {$page}？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-org-delete-confirm = 永久删除组织 {$org}？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-package-delete-confirm = 删除 {$package} {$version}？(y/N)
    .yes =
        Yes
        yes
        Y
        y

## fjerb admin
own-help-admin-user = 用户名
own-help-admin-new_name = 新名称
own-help-admin-email = 电子邮件地址
own-help-admin-full_name = 全名
own-help-cmd-admin-users-list = 列出用户，每页 50 个
own-help-admin-password_stdin = 从标准输入读取密码
own-help-admin-keep_password = 首次登录时无需更改随机密码
own-help-admin-admin = 设为管理员
own-help-admin-restricted = 仅可访问其所属的内容
own-help-admin-notify = 发送通知邮件
own-help-cmd-admin-users-create = 创建账户。未给出 --password-stdin 时，密码随机生成并输出，首次登录时须更改
own-help-admin-new_password = 设置并输出新的随机密码，下次登录时须更改
own-help-admin-no_admin = 取消管理员身份
own-help-admin-lock = 禁止登录
own-help-admin-unlock = 允许再次登录
own-help-admin-unrestricted = 取消该限制
own-help-cmd-admin-users-edit = 更改账户
own-help-cmd-admin-users-rename = 重命名账户
own-help-admin-purge = 连同其仓库、组织和评论
own-help-cmd-admin-users-delete = 删除账户
own-help-admin-token_name = 令牌名称
own-help-cmd-admin-tokens-list = 列出令牌（不显示内容）
own-help-admin-scope = 权限，例如 read:repository 或 write:issue；all 表示全部。可多次给出
own-help-cmd-admin-tokens-create = 创建并输出令牌，之后不再显示
own-help-cmd-admin-tokens-delete = 删除令牌
own-help-admin-id = 列表中名称前的编号
own-help-cmd-admin-runners-list = 列出运行器
own-help-admin-runners-all = 同时列出仓库、组织和用户的运行器
own-help-admin-runner_name = 名称
own-help-admin-description = 用途
own-help-admin-ephemeral = 仅执行一个作业，之后移除
own-help-cmd-admin-runners-add = 新建运行器，并输出其登录所需信息
own-help-cmd-admin-runners-delete = 删除运行器
own-help-cmd-admin-cron-list = 列出任务及其运行时间
own-help-admin-task = 名称
own-help-cmd-admin-cron-run = 立即启动任务
own-help-admin-name = 所有者和名称，例如 drew/old
own-help-admin-query = 仅匹配的，例如 drew/*
own-help-cmd-admin-unadopted-list = 列出这些文件夹
own-help-cmd-admin-unadopted-adopt = 将其纳为仓库
own-help-cmd-admin-unadopted-delete = 删除其文件
own-help-cmd-admin-users = 账户
own-help-cmd-admin-tokens = 账户的访问令牌
own-help-cmd-admin-orgs = 列出所有组织
own-help-admin-email_query = 地址或名称的一部分
own-help-cmd-admin-emails = 列出所有电子邮件地址，或查找其所属用户
own-help-cmd-admin-runners = 整个站点的 Actions 运行器
own-help-cmd-admin-cron = Forgejo 的定时任务
own-help-cmd-admin-unadopted = 服务器上尚未纳为仓库的文件夹
own-help-cmd-admin = 管理员命令：整个站点的账户、令牌、运行器和任务
msg-admin-never = 从未
msg-admin-users-none = 此处没有账户
msg-admin-user-admin = 管理员
msg-admin-user-locked = 已锁定
msg-admin-user-inactive = 未激活
msg-admin-user-restricted = 受限
msg-admin-user-last_login = 上次登录：{$when}
msg-admin-user-created = 已创建账户 {$user}
msg-admin-user-edited = 已更改账户 {$user}
msg-admin-user-password = 密码：{$password}
msg-admin-user-nothing = 没有要更改的内容：请至少给出一个选项
msg-admin-tokens-none = {$user} 没有访问令牌
msg-admin-token-created = 已为 {$user} 创建令牌 {$name}。令牌不会再次显示：
msg-admin-token-deleted = 已删除 {$user} 的令牌 {$name}
msg-admin-orgs-none = 此处没有组织
msg-admin-emails-none = 没有匹配的地址
msg-admin-cron-times = 上次 {$last}，下次 {$next}
msg-admin-cron-started = 已启动 {$task}
msg-admin-unadopted-none = 没有这样的文件夹
msg-admin-unadopted-adopted = {$repo} 现在是仓库
msg-admin-unadopted-name = {$name} 不是“所有者/名称”的形式，例如 drew/old
msg-admin-email-second = ，非主要地址
msg-admin-email-unverified = ，未验证
msg-admin-user-delete-confirm = 删除账户 {$user}？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-admin-user-purge-confirm = 永久删除账户 {$user} 及其仓库、组织和评论？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-admin-token-delete-confirm = 删除 {$user} 的令牌 {$name}？(y/N)
    .yes =
        Yes
        yes
        Y
        y
msg-admin-unadopted-delete-confirm = 永久删除服务器上 {$repo} 的文件？(y/N)
    .yes =
        Yes
        yes
        Y
        y

## settings and accounts
own-help-setup-add = 保留已登录的账户，作为另一个账户
own-help-setup-no_browser = 输出地址供其他设备的浏览器打开，并询问其最终到达的地址
own-help-setup-account = 仅登出多个账户中的这一个
own-help-cmd-auth-accounts = 列出已登录的账户，* 表示正在使用的账户
own-help-setup-switch_name = 账户名。不给出则为两个账户中的另一个
own-help-cmd-auth-switch = 切换到某服务器的另一个账户
own-help-setup-user = 您的用户名
own-help-setup-scope = 权限，例如 read:repository 或 write:issue，可多次给出。不给出则为全部
own-help-setup-token_name = 令牌名称
own-help-setup-otp = 两步验证码，需要时会询问
own-help-setup-password_stdin2 = 从标准输入读取密码
own-help-setup-print = 输出令牌，而不用其登录
own-help-cmd-auth-create-token = 使用密码登录：创建访问令牌，并仅保存该令牌
own-help-setup-action = git 的请求
own-help-cmd-auth-git-credential = 供 git 使用：提供已登录服务器的用户名和密码
own-help-cmd-auth-setup-git = 让 git 对 https 地址使用您的登录信息。适用于所有服务器或 --host 指定的服务器
own-help-setup-name = host、remote、account 或 token-command
own-help-setup-global = 适用于所有仓库，而不仅是当前仓库
own-help-cmd-config-list = 列出设置
own-help-cmd-config-get = 输出某项设置
own-help-setup-value = 值
own-help-cmd-config-set = 更改设置。给出 --host 时仅适用于该服务器
own-help-cmd-config-unset = 移除设置
own-help-cmd-config = 设置，适用于您或某个仓库。保存在 git 设置的 fjerb 部分
msg-account-unknown = 您未以 {$name} 的身份登录 {$host}。请参阅 `fj auth accounts` 和 `fj auth login --add`
msg-account-in_use = {$host} 现在使用 {$name}
msg-account-still = {$name} 保持登录。使用 `fj auth switch {$name}` 切换回去
msg-account-signed_out = 已从 {$host} 登出 {$name}
msg-account-nameless = （无法查询用户：令牌已失效或服务器无响应）
msg-account-only_one = {$host} 上没有其他账户。使用 `fj auth login --add` 添加
msg-account-which = 哪一个？{$names}
msg-token-no_host = 已设置 FJERB_TOKEN，但未说明用于哪个服务器。请同时设置 FJERB_HOST，例如 git.example.com
msg-token-command_failed = {$host} 的 token-command 未给出令牌。请参阅 `fj config list`
msg-token-already = 您已登录 {$host}。使用 --add 添加另一个账户
msg-token-made = 已创建访问令牌 {$name}
msg-token-signed_in = 已登录 {$host}
msg-login-elsewhere = 在任意浏览器中打开此地址并授权。最终页面将无法加载；请复制其地址，以 http://127.0.0.1:26218/ 开头
msg-git-set_up = git 现在使用您在 {$host} 的登录信息
msg-config-none = 没有任何设置
msg-config-unknown = 没有设置 {$name}，仅有 {$names}
msg-config-no_repo = 此处没有仓库。使用 --global 设置所有仓库
msg-config-bad_host = {$value} 不是服务器名称，例如 git.example.com
msg-config-empty = 值为空。要移除设置，请使用 `fj config unset`
msg-config-host_for_host = 不能为某个服务器设置 host：请去掉 --host
msg-config-only_here = {$name} 只能为单个仓库设置
msg-config-only_global = {$name} 只能使用 --global 设置
msg-config-needs_host = 请使用 --host 说明用于哪个服务器
msg-config-not_set = 此处未设置 {$name}
msg-token-password = {$user} 在 {$host} 的密码：{" "}
msg-token-otp = 两步验证码：{" "}
msg-login-came_back = 页面地址：{" "}
msg-config-here = {" "}（当前仓库）

## files on the server, quotas, times
own-help-more-path = 文件在仓库中的路径
own-help-more-branch = 分支。不给出则为默认分支
own-help-more-new_branch = 将提交放到此名称的新分支
own-help-more-message = 提交信息
own-help-more-since = 从这一天开始，例如 2026-12-31
own-help-more-before = 在这一天之前
own-help-more-from = 内容所在文件，或 - 表示标准输入。不给出则打开编辑器
own-help-cmd-repo-write-file = 无需克隆即可添加或更改文件
own-help-cmd-repo-delete-file = 无需克隆即可删除文件
own-help-more-user = 仅此用户的
own-help-cmd-repo-times = 列出所有工单和合并请求花费的时间
own-help-more-hook_url = 新地址
own-help-more-hook_events = 今后通知的事件，取代现有的事件，可多次给出
own-help-more-on = 启用
own-help-more-off = 停用
own-help-cmd-repo-hooks-edit = 更改 Webhook。未给出的内容保持不变
own-help-more-wait = 等待运行结束并显示结果。运行失败时命令也失败
own-help-more-files = 列出占用空间的内容，最大的在前
own-help-more-org = 组织
own-help-cmd-org-quota = 显示已用空间和限额
own-help-cmd-user-quota = 显示您已用的空间和限额
own-help-cmd-org-hooks = 组织所有仓库的 Webhook
own-help-cmd-user-hooks = 您所有仓库的 Webhook
msg-repo-file-added = 已在提交 {$commit} 中添加 {$path}
msg-repo-file-changed = 已在提交 {$commit} 中更改 {$path}
msg-repo-file-deleted = 已在提交 {$commit} 中删除 {$path}
msg-repo-file-unchanged = {$path} 已是如此
msg-repo-file-none = 没有文件 {$path}
msg-repo-file-not_a_file = {$path} 不是文件
msg-repo-file-binary = {$path} 不是文本。请使用 --from 给出新内容
msg-repo-times-none = 没有记录时间
msg-hooks-not_taken = 服务器忽略了：{$event}
msg-runs-not_told = 工作流已启动，但此服务器未说明对应的运行。请参阅 `fj actions runs list`
msg-quota-none = 此服务器没有限额
msg-quota-no_files = 没有内容
msg-quota-no_limit = 服务器未说明限额，但仍可能有限额
msg-quota-repos = 仓库：
msg-quota-lfs = LFS：
msg-quota-releases = 发行版文件：
msg-quota-issues = 工单附件：
msg-quota-artifacts = 构建产物：
msg-quota-packages = 软件包：
msg-quota-all = 总计：
msg-quota-limit = {$what} 的限额：
msg-quota-of = {$used} / {$limit}
msg-quota-unlimited = 无
msg-quota-full = 已满
own-help-cmd-admin-hooks = 站点所有仓库的 Webhook
own-help-admin-new_repos = 不用于所有仓库：今后新建的每个仓库都会得到一份副本。Forgejo 不会列出这种 Webhook，请记下编号
own-help-cmd-user-apps = 您的 OAuth 应用：用户可以用此处的账户登录的程序
own-help-cmd-user-apps-list = 列出应用（不显示密钥）
own-help-cmd-user-apps-add = 添加应用并输出其 ID 和密钥，密钥之后不再显示
own-help-cmd-user-apps-edit = 更改应用。未给出的内容保持不变，但会生成新密钥，旧密钥随即失效
own-help-cmd-user-apps-delete = 删除应用，之后无法再用它登录
own-help-apps-id = 列表中应用前的编号
own-help-apps-name = 询问用户是否允许登录时显示的名称
own-help-apps-new_name = 新名称
own-help-apps-redirect = Forgejo 将用户送回的地址，可多次给出
own-help-apps-new_redirect = 今后 Forgejo 将用户送回的地址，取代现有的地址，可多次给出
own-help-apps-public = 应用无法保密，例如用户电脑上的程序
own-help-apps-confidential = 应用可以保密，例如服务器
own-help-apps-new_secret = 只更换密钥
msg-admin-hooks-not_listed = Forgejo 不会列出此 Webhook。更改或删除它时需要编号
msg-apps-none = 您没有 OAuth 应用
msg-apps-public = 公开
msg-apps-added = 已添加应用 {$name}，编号 {$id}
msg-apps-edited = 已更改应用 {$name}，编号 {$id}
msg-apps-client_id = 客户端 ID：{$id}
msg-apps-secret = 密钥：{$secret}
msg-apps-once = 密钥不会再次显示
msg-apps-edit-confirm = 这会为 {$name} 生成新密钥，旧密钥随即失效。继续吗？(y/N)
msg-apps-delete-confirm = 删除应用 {$name}？(y/N)
own-help-cmd-admin-quota = 用户和组织可以使用的空间
own-help-cmd-admin-quota-show = 显示某人已用的空间及其限额
own-help-cmd-admin-quota-rules = 规则：一个限额，以及计入其中的内容
own-help-cmd-admin-quota-rules-list = 列出规则
own-help-cmd-admin-quota-rules-create = 创建规则。加入组之前对任何人都不生效
own-help-cmd-admin-quota-rules-edit = 更改规则，对所有含此规则的组中的人生效
own-help-cmd-admin-quota-rules-delete = 删除规则，并从所有组中移除
own-help-cmd-admin-quota-groups = 组：规则，以及规则适用的用户和组织
own-help-cmd-admin-quota-groups-list = 列出组及其规则
own-help-cmd-admin-quota-groups-create = 创建组
own-help-cmd-admin-quota-groups-delete = 删除组，其规则保留
own-help-cmd-admin-quota-groups-add-rule = 为组添加规则
own-help-cmd-admin-quota-groups-remove-rule = 从组中移除规则
own-help-cmd-admin-quota-groups-users = 列出组中的成员
own-help-cmd-admin-quota-groups-add-user = 将用户或组织加入组。此后只允许其各组规则中提到的内容
own-help-cmd-admin-quota-groups-remove-user = 将用户或组织移出组。不在任何组中时，适用服务器自身的限额
own-help-admin-quota-user = 用户或组织的名称
own-help-admin-quota-rule = 规则名称
own-help-admin-quota-group = 组名称
own-help-admin-quota-limit = 允许的大小，例如 500MB、1.5GB、2GiB 或 unlimited（无限制）。0 表示完全不允许
own-help-admin-quota-for = 计入的内容。多次给出时，计算它们的总和
own-help-admin-quota-new_for = 今后计入的内容，取代现有的。多次给出时，计算它们的总和
own-help-admin-quota-with_rule = 组所含的规则，必须已存在，可多次给出
msg-admin-quota-no_rules = 没有规则
msg-admin-quota-no_groups = 没有组
msg-admin-quota-no_users = 组 {$name} 中没有成员
msg-admin-quota-no_rule = 没有规则 {$name}
msg-admin-quota-no_group = 没有组 {$name}
msg-admin-quota-not_in = {$name} 不在组 {$group} 中
msg-admin-quota-empty = 没有规则
msg-admin-quota-unlimited = 无限制
msg-admin-quota-added = {$user} 已加入组 {$name}
msg-admin-quota-removed = {$user} 已移出组 {$name}
msg-admin-quota-refused = {$user} 的各组规则都没有提到以下内容，因此 Forgejo 会拒绝：{$what}
msg-admin-quota-size = {$size} 不是大小。例如 500MB、1.5GB、2GiB 或 unlimited
msg-admin-quota-rule-confirm = 删除规则 {$name}，包括从所有组中移除？(y/N)
msg-admin-quota-group-confirm = 删除组 {$name}？(y/N)
