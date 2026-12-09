sudo find / \( -path /proc -o -path /sys \) -prune -o -type f -regextype posix-extended \
  -iregex '.*\.(mp3|wav|flac|aac|m4a|ogg|wma|aiff|mid|mp4|mkv|avi|mov|wmv|flv|webm|m4v|mpg|mpeg|3gp)' \
  -print > ~/media.txtsudo find / \( -path /proc -o -path /sys \) -prune -o -type f -regextype posix-extended \

  -iregex '.*\.(mp3|wav|flac|aac|m4a|ogg|wma|aiff|mid|mp4|mkv|avi|mov|wmv|flv|webm|m4v|mpg|mpeg|3gp)' \

  -print > ~/media.txt
