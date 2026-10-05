{ lib, bash, coreutils, self, makeShellScript, jvscripts }:
makeShellScript {
  name = "review-requested";
  src  = self + "/review-requested";
  propagatedBuildInputs = [ bash coreutils jvscripts.open-prs ];
  meta = with lib; {
    description = "Display pull requests where the current user is requested to review";
    license = licenses.gpl3;
  };
}
