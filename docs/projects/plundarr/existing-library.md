---
title: Bring an existing movie or TV library
description: Register movies and shows in their current folders and verify a sample before importing the rest.
icon: material/folder-multiple-image
---

# Bring an existing movie or TV library

Use Library Import in Radarr or Sonarr to register files already in their final library folders. Try one movie or one series first. You can do this before connecting indexers or download clients.

## Check the folders

Have a current backup of the media and any existing manager configuration. In the generated Plundarr project, `HOST_MOVIES_PATH` should point to the host directory that contains your movie folders. Radarr sees it as `/movies`. Likewise, `HOST_TV_PATH` points to the directory containing your series folders, which Sonarr sees as `/tv`. Keep the download and incomplete folders outside both libraries.

The import screen matches one folder per movie or series. A movie folder might look like `/movies/Big Buck Bunny (2008)/Big Buck Bunny (2008).mkv`. For a series, keep the episodes inside its series folder, with recognizable episode numbers such as `S01E01`. If your files are loose in a single directory, organize a sample before continuing.

## Register one title in place

1. Open **Movies → Library Import** in Radarr or **Series → Library Import** in Sonarr. Choose the parent library folder, `/movies` or `/tv`. If the folder is empty or inaccessible, check the host mount and the manager's [filesystem permissions](../../guides/storage-and-permissions.md) before continuing.
2. Clear any preselected folders and select only the movie or series you want to try. Compare the proposed title and year with the folder. For a remake or ambiguous name, use the match selector to pick the correct entry. Leave uncertain matches unchecked.
3. Set monitoring to **None** for the sample and choose a quality profile. Leave any search-on-add option off. Confirm the selection count is one and import it. Leave move and rename actions alone while checking the result.
4. Open the movie in Radarr or the series in Sonarr once the scan completes. Confirm the movie has a file at its original path, or open a known episode and check that Sonarr associated the correct file. If the title appears with missing files, check the path, permissions, and episode numbering before importing more.

## Check playback and continue

If you use Plex or Jellyfin, scan the existing movie or TV library and play a few seconds of the same movie or episode. If you are adding the library to a new server, choose the media server's mounted path. Generated Plex uses `/movies` and `/tv`. Generated Jellyfin uses `/data/movies` and `/data/tv` when its media root contains those folders. See [media server setup](../presets/media-servers-and-books.md) if the server cannot see the files that the manager found.

Once the sample matches and plays, return to Library Import and repeat for the remaining folders in batches. Enable monitoring only for titles you want the manager to acquire or upgrade. To automate future downloads, [connect your applications](connect-applications.md).
