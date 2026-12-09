{ ... }:

{
  programs.anki = {
    enable = true;
    profiles."Nathan" = {
      default = true;
      sync = {
        url = "https://anki.nathan-fouere.com/";
        autoSync = true;
        syncMedia = true;
      };
    };
  };
}
