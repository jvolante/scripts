{ lib, bash, coreutils, git, self, makeShellScript }:
makeShellScript {
  name = "git-squash-wip";
  src = self + "/git-squash-wip";
  propagatedBuildInputs = [ bash coreutils git ];
  meta = with lib; {
    description = "Squash wip commits into the following non-wip commits";
    license = licenses.gpl3;
  };
}
