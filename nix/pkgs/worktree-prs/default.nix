{ lib, bash, coreutils, findutils, gawk, gh, git, self, makeShellScript }:
makeShellScript {
  name = "worktree-prs";
  src  = self + "/worktree-prs";
  propagatedBuildInputs = [ bash coreutils findutils gawk gh git ];
  meta = with lib; {
    description = "List worktree branches across repositories grouped by pull request status";
    license = licenses.gpl3;
  };
}
