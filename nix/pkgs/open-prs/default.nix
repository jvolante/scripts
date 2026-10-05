{ lib, bash, gh, jq, self, makeShellScript }:
makeShellScript {
  name = "open-prs";
  src  = self + "/open-prs";
  propagatedBuildInputs = [ bash gh jq ];
  meta = with lib; {
    description = "Display all open PRs organized by repository";
    license = licenses.gpl3;
  };
}
