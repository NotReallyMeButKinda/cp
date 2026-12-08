$ext = '.mp3','.wav','.flac','.aac','.m4a','.ogg','.wma','.aiff','.mid',

       '.mp4','.mkv','.avi','.mov','.wmv','.flv','.webm','.m4v','.mpg','.mpeg','.3gp'



Get-ChildItem C:\Users -Recurse -File -Force -EA SilentlyContinue |

    Where-Object { $_.Extension -in $ext } |

    Select-Object FullName