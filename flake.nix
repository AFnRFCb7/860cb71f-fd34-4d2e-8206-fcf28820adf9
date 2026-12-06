{
    inputs =
        {
            sequential.url = "github:AFnRFCb7/404a4e0b-3126-4dcc-a59b-5590bc5917f6" ;
            write-shell-json-application.url = "github:AFnRFCb7/75785aa4-b09d-4224-92b3-f4ac9616efa2" ;
        } ;
    outputs =
        { self , sequential , write-shell-json-application } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            check =
                                system : runNixOSTest : { remote , scratch , target } @arguments : { expected , ignore , setup } :
                                    runNixOSTest
                                        {
                                            name = "check" ;
                                            nodes.client =
                                                { config , pkgs , ... } :
                                                    {
                                                        config =
                                                            {
                                                                environment.systemPackages =
                                                                    [
                                                                        (
                                                                            pkgs.writeShellApplication
                                                                                {
                                                                                    name = "baseline" ;
                                                                                    runtimeInputs = [ config.sequential.packages.setup pkgs.coreutils pkgs.diffutils pkgs.git ] ;
                                                                                    text =
                                                                                        ''
                                                                                            sequential
                                                                                            ORIGIN="$( mktemp --directory )"
                                                                                            cd "$ORIGIN"
                                                                                            git init
                                                                                            git config user.email "tester@tester"
                                                                                            git config user.name "tester"
                                                                                            ${ pkgs.writeShellApplication { name = "setup" ; runtimeInputs = [ pkgs.coreutils pkgs.git ] ; text = setup ; } }/bin/setup
                                                                                            WORK="$( mktemp --directory )"
                                                                                            cd "$WORK"
                                                                                            git init
                                                                                            git config user.email "tester@tester"
                                                                                            git config user.name "tester"
                                                                                            git remote add "${ remote }" "$ORIGIN"
                                                                                            git config alias.baseline ''"!${ config.baseline arguments }/bin/baseline"''
                                                                                            git baseline
                                                                                            diff --exclude=.git ${ builtins.concatStringsSep " " ( builtins.map ( value : "--exclude=${ lib.escapeShellArg value }" ) ignore ) } --recursive --unified "${ expected }" .
                                                                                            BRANCH="$( git rev-parse --abbrev-ref HEAD)"
                                                                                            if [[ "$BRANCH" != "${ scratch }0000000000000000" ]]
                                                                                            then
                                                                                                exit 9
                                                                                            fi
                                                                                        '' ;
                                                                                }
                                                                        )
                                                                    ] ;
                                                            } ;
                                                        imports = [ implementation ] ;
                                                    } ;
                                            testScript =
                                                ''
                                                    client.wait_for_unit("multi-user.target")
                                                    client.succeed("baseline")
                                                '' ;
                                        } ;
                            implementation =
                                { lib , pkgs , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config.baseline =
                                                        { remote , scratch , target } :
                                                            config.write-shell-json-application
                                                                {
                                                                    name = "baseline" ;
                                                                    output = true ;
                                                                    runtimeInputs = [ config.sequential.packages.use pkgs.coreutils pkgs.git ] ;
                                                                    text =
                                                                        ''
                                                                            STATUS="$( git status --porcelain )" || exit 9
                                                                            if [[ -n "$STATUS" ]]
                                                                            then
                                                                                echo "Working tree is not clean; aborting." >&2
                                                                                exit 9
                                                                            fi
                                                                            if ! git fetch "${ remote }" "+${ target }:refs/remotes/${ remote }/${ target }" > /dev/null 2>&1
                                                                            then
                                                                                git switch --orphan "${ target }"
                                                                                git commit --m "" --allow-empty --allow-empty-message
                                                                                git push "${ remote }" "${ target }"
                                                                                git fetch "${ remote }" "+${ target }:refs/remotes/${ remote }/${ target }"
                                                                            fi
                                                                            SEQUENTIAL="$( sequential )"
                                                                            git switch --create "${ scratch }$SEQUENTIAL" "${ remote }/${ target }"
                                                                        '' ;
                                                                } ;
                                                    imports  = [ ( sequential.lib { } ).implementation ( write-shell-application.lib { } ).implementation ] ;
                                                    options.baseline = lib.mkOption { readOnly = true ; type = lib.types.functionTo lib.types.package ; } ;
                                                } ;
                            in
                                {
                                    check = check ;
                                    checks =
                                        system : runNixOSTest :
                                            {
                                                no-repository = check system runNixOSTest { remote = "origin" ; scratch = "scratch/" ; target = "main" ; } { expected = ./checks/no-repository ; ignore = [ ] ; setup = "" ; } ;
                                                repository =
                                                    let
                                                        setup =
                                                            ''
                                                                git switch --create main
                                                                echo 170 > 139
                                                                git add 139
                                                                git commit -m "" --allow-empty-message
                                                            '' ;
                                                        in check system runNixOSTest { remote = "origin" ; scratch = "scratch/" ; target = "main" ; } { expected = ./checks/repository ; ignore = [ "ignore" ] ; setup = setup ; } ;
                                            } ;
                                    implementation = output implementation ;
                                } ;
            } ;
}