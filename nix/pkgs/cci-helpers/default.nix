{ lib, curl, git, sd, jq, gawk, self, makeShellInitModule, jvscripts }:
makeShellInitModule {
  moduleName = "cci";
  src        = self + "/shellinit_rc/cci.sh";
  profileD   = true;
  propagatedBuildInputs = [ jvscripts.api-curl-helpers curl git sd jq gawk ];
  meta = with lib; {
    description = "shellinit module providing CircleCI shell helpers";
    license = licenses.gpl3;
  };
}
