;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; git repositories, without the program git
(import ./git/error
        ./git/config
        ./git/object
        ./git/repository
        ./git/history
        ./git/worktree
        ./git/address
        ./git/credentials
        ./git/remote
        (only-in ./git/transport current-ssl-context))
(export GitError
        GitError?
        git-error?
        git-error-reason
        ;; a repository
        Repository?
        Repository-git-dir
        Repository-common-dir
        Repository-worktree
        open-repository
        discover-repository
        init-repository
        ;; settings
        read-config
        parse-config
        config-ref
        config-ref-all
        config-true?
        config-set!
        Repository-settings
        repository-config
        reload-config!
        ;; objects
        object-id?
        read-object
        has-object?
        write-object!
        read-tree
        TreeEntry?
        TreeEntry-mode
        TreeEntry-name
        TreeEntry-id
        tree-entry-kind
        peel
        ;; commits
        read-commit
        Commit?
        Commit-id
        Commit-tree
        Commit-parents
        Commit-author
        Commit-committer
        Commit-message
        commit-summary
        commit-body
        commit-time
        merge-base
        commits-since
        ;; refs
        valid-ref-name?
        resolve-revision
        read-ref
        symbolic-ref
        head-ref
        head-id
        list-refs
        update-ref!
        delete-ref!
        set-symbolic-ref!
        ;; the worktree
        status
        Change?
        Change-path
        Change-staged
        Change-unstaged
        checkout!
        checkout-tree!
        ;; other repositories
        remote-names
        remote-url
        add-remote!
        remove-remote!
        set-upstream!
        upstream-of
        fetch!
        push!
        clone!
        RefUpdate?
        RefUpdate-name
        RefUpdate-old
        RefUpdate-new
        RefUpdate-status
        RefUpdate-reason
        rewrite-address
        current-credentials
        current-ssl-context)
