### To Create multiple env (dev, TE1, Prod) there are two ways
1. using workspaces - 
    Multiple named sections within a single backend

    Pros
        Easy to start
        Convenient terraform wrokspace
        Minimize code duplication
    Cons
        Prone to human error (change could be applied to differet env, by mistake )
        State sotred within same backend (passwords is shared for all env, secruity threat)
        Codebase doesn't show deployement configs, could be difficult to find out
    So monstly reduces duplication, but we might not know which env we are and can make mistakes
    You set up variables,and then deploy thinking you are in DEV, but you deplpyed to TE1, boom lot to debug and fix

2. File structure
    Directory layput provides separation.  modules provide reuse

    Pros
        Isolation of backends, imporved security, decreased potential for human error
        codebase fully represent deployed state
    Cons
        Multiple terraform apply required to provision
        More code duplication, but can be minimized with modules
        