{ lib, bash, coreutils, curl, gh, git, jq, opencode, systemd, self, makeShellScript, jvscripts }:
makeShellScript {
  name = "fix-ci-failures";
  src  = self + "/fix-ci-failures";
  propagatedBuildInputs = [ bash coreutils curl gh git jq opencode systemd jvscripts.open-prs ];
  meta = with lib; {
    description = "Dispatch opencode agents to investigate pull requests with failing CI";
    license = licenses.gpl3;
  };
}
