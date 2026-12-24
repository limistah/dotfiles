# Nushell config. Nushell loads its own defaults first, so this file only
# holds changes. See `config nu --doc` for every option.

$env.config.show_banner = false
$env.config.edit_mode = "vi"
$env.config.cursor_shape.emacs = "block"

$env.config.keybindings ++= [
    {
        name: delete_one_word_backward
        modifier: alt
        keycode: backspace
        mode: [emacs, vi_normal, vi_insert]
        event: { edit: backspaceword }
    }
]

# cd into a directory and list it
def --env cx [dir: path] {
    cd $dir
    ls -l
}

alias l = ls --all
alias c = clear
alias ll = ls -l
alias lt = tree -L 2
alias v = nvim

# Git
alias gc = git commit -m
alias gca = git commit -a -m
alias gp = git push origin HEAD
alias gpu = git pull origin
alias gst = git status
alias glog = git log --graph --topo-order --pretty='%w(100,0,6)%C(yellow)%h%C(bold)%C(black)%d %C(cyan)%ar %C(green)%an%n%C(bold)%C(white)%s %N' --abbrev-commit
alias gdiff = git diff
alias gco = git checkout
alias gb = git branch
alias gba = git branch -a
alias gadd = git add
alias ga = git add -p
alias gcoall = git checkout -- .
alias gr = git remote
alias gre = git reset

# Kubernetes
alias k = kubectl
alias ka = kubectl apply -f
alias kg = kubectl get
alias kd = kubectl describe
alias kdel = kubectl delete
alias kl = kubectl logs -f
alias kgpo = kubectl get pod
alias kgd = kubectl get deployments
alias ke = kubectl exec -it
alias kc = kubectx
alias kns = kubens
