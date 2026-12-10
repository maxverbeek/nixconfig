{
  nixos.programs.reviewr =
    { my, ... }:
    {
      my.cachePackages.reviewr = my.pkgs.reviewr;
      environment.systemPackages = [ my.pkgs.reviewr ];
    };
}
