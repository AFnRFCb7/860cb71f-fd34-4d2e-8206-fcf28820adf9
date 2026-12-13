{
    inputs =
        {
            bootstrap.url = "github:AFnRFCb7/be0cfbe6-f274-4046-82a7-638d6f10e662" ;
            write-lazy-shell-application.url = "github:AFnRFCb7/75785aa4-b09d-4224-92b3-f4ac9616efa2" ;
        } ;
    outputs =
        { bootstrap , self , write-lazy-shell-application } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            adapter =
                                { channels , top } :
                                    let
                                        application =
                                            { posts , remote , scratch , target } :
                                                {
                                                    exports = [ ] ;
                                                    mounts =
                                                        builtins.listToAttrs
                                                            (
                                                                builtins.concatLists
                                                                    [
                                                                        ( builtins.map ( { name , value } : { name = "channels/${ name }" ; value = { source = value ; type = "read-write-bind-file" ; } ; } ) channels )
                                                                        [
                                                                            { name = "standard-error" ; value = { source = "2" ; type = "pipe" ; } ; }
                                                                            { name = "top" ; value = { source = top ; type = "read-write-bind-directory" ; } ; }
                                                                        ]
                                                                    ]
                                                            ) ;
                                                    input = false ;
                                                    name = "baseline" ;
                                                    output = false ;
                                                    posts = posts ;
                                                    runtime-inputs = builtins.trace "4969153539362274" ( { config , pkgs , ... } : [ ( config.bootstrap { email = "WRONG" ; name = "WRONG" ; posts = [ ] ; target = "WRONG" ; } ) config.sequential.packages.use pkgs.coreutils pkgs.git ] ) ;
                                                    text =
                                                        ''
                                                            cd /mounts/top/work
                                                            STATUS="$( git status --porcelain 2>> /mounts/channels/status-error )"
                                                            if [[ -n "$STATUS" ]]
                                                            then
                                                                printf '%s\n' "Working tree is not clean" >> /mounts/standard-error
                                                                exit 9
                                                            fi
                                                            if ! git fetch "${ remote }" "${ target }" >> /mounts/channels/fetch-1-output 2>> /mounts/channels/fetch-1-error
                                                            then
                                                                bootstrap >> /mounts/channels/bootstrap-output 2>> /mounts/channels/bootstrap-error
                                                                git push "${ remote }" "${ target }" >> /mounts/channels/push-output 2>> /mounts/channels/push-error
                                                                git fetch "${ remote }" "${ target }" >> /mounts/channels/fetch-2-output 2>> /mounts/channels/fetch-2-error
                                                            fi
                                                            SEQUENTIAL="$( sequential 2>> /mounts/channels/sequential-error )"
                                                            git switch --create "${ scratch }$SEQUENTIAL" "${ remote }/${ target }" >> /mounts/channels/switch-output 2>> /mounts/channels/switch-error
                                                        '' ;
                                                } ;
                                        implementation =
                                            { config , lib , pkgs , ... } :
                                                {
                                                    config.baseline = config.write-lazy-shell-application application ;
                                                    imports = [ ( bootstrap.lib { input = input ; output = output ; } ).implementation ] ;
                                                    options.baseline = lib.mkOption { type = lib.types.functionTo lib.types.package ; } ;
                                                } ;
                                        in
                                            {
                                                check =
                                                    check-directory : system : runNixOSTest : { posts , post-verification , redaction , setup-origin , setup-work , status } : { bootstrap-error , bootstrap-output , fetch-1-error , fetch-1-output , fetch-2-error , fetch-2-output , push-error , push-output , sequential-error , status-error , switch-error , switch-output } @expected :
                                                        let
                                                            checker = write-lazy-shell-application.lib { input = input ; output = output ; } ;
                                                            observed = builtins.listToAttrs channels ;
                                                            source = "${ check-directory }/top" ;
                                                            in
                                                                checker.check
                                                                    system
                                                                    runNixOSTest
                                                                    {
                                                                        runtime-inputs =
                                                                            builtins.trace "7168824455585767" (
                                                                            { config , pkgs , ... } :
                                                                                [
                                                                                    pkgs.coreutils
                                                                                    pkgs.git
                                                                                    config.sequential.packages.setup
                                                                                    (
                                                                                        pkgs.writeShellApplication
                                                                                            {
                                                                                                name = "setup-origin" ;
                                                                                                runtimeInputs = [ pkgs.coreutils pkgs.git ] ;
                                                                                                text = setup-origin ;
                                                                                            }
                                                                                    )
                                                                                    (
                                                                                        pkgs.writeShellApplication
                                                                                            {
                                                                                                name = "setup-work" ;
                                                                                                runtimeInputs = [ pkgs.coreutils pkgs.git ] ;
                                                                                                text = setup-work ;
                                                                                            }
                                                                                    )
                                                                                ] ) ;
                                                                        text =
                                                                            ''
                                                                                sequential
                                                                                mkdir --parents ${ source }/origin
                                                                                cd ${ source }/origin
                                                                                git init > /dev/null 2>&1
                                                                                setup-origin
                                                                                mkdir --parents ${ source }/work
                                                                                cd ${ source }/work
                                                                                git init > /dev/null 2>&1
                                                                                setup-work
                                                                            '' ;
                                                                    }
                                                                    ( application { posts = posts ; remote = "origin" ; scratch = "scratch/" ; target = "main" ; } )
                                                                    { arguments = [ ] ; exports = { } ; standard-input = null ; }
                                                                    { implementation = implementation ; status = status ; standard-output = "" ; }
                                                                    {
                                                                        runtime-inputs =
                                                                            builtins.trace "5626368533222367" (
                                                                            { pkgs , ... } :
                                                                                [
                                                                                    pkgs.git
                                                                                    (
                                                                                        pkgs.writeShellApplication
                                                                                            {
                                                                                                name = "diff" ;
                                                                                                runtimeInputs = [ pkgs.coreutils pkgs.gnused pkgs.diffutils ] ;
                                                                                                text =
                                                                                                    builtins.concatStringsSep
                                                                                                        "\n"
                                                                                                        (
                                                                                                            builtins.concatLists
                                                                                                                [
                                                                                                                    ( builtins.map ( name : ''sed -e "s#$1#${ redaction }#" ${ builtins.getAttr name observed } > ${ builtins.getAttr name observed }.redacted'' ) ( builtins.attrNames expected ) )
                                                                                                                    ( builtins.map ( name : ''diff --unified=3 ${ builtins.toFile "expected.${ name }" ( builtins.getAttr name expected ) } ${ builtins.getAttr name observed }.redacted'' ) ( builtins.attrNames expected ) )
                                                                                                                    ( builtins.map ( name : ''diff --unified=3 ${ builtins.toFile "expected.${ name }" ( builtins.getAttr name expected ) } ${ builtins.getAttr name observed }.redacted'' ) ( builtins.attrNames observed ) )
                                                                                                                ]
                                                                                                        ) ;
                                                                                            }
                                                                                    )
                                                                                ] ) ;
                                                                        text =
                                                                            ''
                                                                                BRANCH="$( git -C ${ source }/work rev-parse --abbrev-ref HEAD )"
                                                                                if [[ "$BRANCH" != "scratch/0000000000000001" ]]
                                                                                then
                                                                                    echo wrong branch "$BRANCH" >&2
                                                                                    exit 9
                                                                                fi
                                                                                if ! git -C ${ source }/work merge-base --is-ancestor origin/main HEAD
                                                                                then
                                                                                    printf '%s\n' "Branch is not fast-forward mergeable to main" >&2
                                                                                    exit 9
                                                                                fi
                                                                                COMMIT_HASH="$( git -C ${ source }/work rev-parse --short HEAD )"
                                                                                diff "$COMMIT_HASH"
                                                                            '' ;
                                                                    }
                                                                    {
                                                                        runtime-inputs = builtins.trace "8746696954456717" ( { pkgs , ... } : [ pkgs.coreutils pkgs.git ] ) ;
                                                                        text = post-verification ;
                                                                    } ;
                                                implementation = implementation ;
                                            } ;
                                channels = [ "bootstrap-error" "bootstrap-output" "fetch-1-error" "fetch-1-output" "fetch-2-error" "fetch-2-output" "push-error" "push-output" "sequential-error" "status-error" "switch-error" "switch-output" ] ;
                                check =
                                    let
                                        a =
                                            adapter
                                                {
                                                    channels = builtins.map ( channel : { name = channel ; value = "${ check-directory }/channels/${ channel }" ; } ) channels ;
                                                    top = "${ check-directory }/top" ;
                                                } ;
                                        check-directory = "/build/check/bootstrap" ;
                                        in a.check check-directory ;
                                in
                                    {
                                        check = check ;
                                        checks =
                                            system : runNixOSTest :
                                                {
                                                    easy =
                                                        check
                                                            system
                                                            runNixOSTest
                                                                {
                                                                    posts = [ ] ;
                                                                    post-verification = "" ;
                                                                    redaction = "6968338867292686" ;
                                                                    setup-origin =
                                                                        ''
                                                                            git symbolic-ref --quiet HEAD refs/heads/main > /dev/null 2>&1
                                                                            git config user.email "origin@test" > /dev/null 2>&1
                                                                            git config user.name "origin test" > /dev/null 2>&1
                                                                            git commit --allow-empty --allow-empty-message -m "" --quiet
                                                                        '' ;
                                                                    setup-work =
                                                                        ''
                                                                            git remote add origin ../origin
                                                                            git config user.email "test@work" > /dev/null 2>&1
                                                                            git config user.name "test work" > /dev/null 2>&1
                                                                            git fetch --quiet origin main
                                                                        '' ;
                                                                    status = 0 ;
                                                                }
                                                                {
                                                                    bootstrap-error = "" ;
                                                                    bootstrap-output = "" ;
                                                                    fetch-1-error =
                                                                        ''
                                                                            From ../origin
                                                                             * branch            main       -> FETCH_HEAD
                                                                        '' ;
                                                                    fetch-1-output = "" ;
                                                                    fetch-2-error = "" ;
                                                                    fetch-2-output = "" ;
                                                                    push-error = "" ;
                                                                    push-output = "" ;
                                                                    sequential-error = "" ;
                                                                    status-error = "" ;
                                                                    switch-error =
                                                                        ''
                                                                            Switched to a new branch 'scratch/0000000000000001'
                                                                        '' ;
                                                                    switch-output =
                                                                        ''
                                                                            branch 'scratch/0000000000000001' set up to track 'origin/main'.
                                                                        '' ;
                                                                } ;
                                                } ;
                                        implementation =
                                            let
                                                a =
                                                    adapter
                                                        {
                                                            channels = builtins.map ( channel : { name = channel ; value = "/dev/null" ; } ) channels ;
                                                            top = "$( pwd )" ;
                                                        } ;
                                                in a.implementation ;
                                    } ;
            } ;
}