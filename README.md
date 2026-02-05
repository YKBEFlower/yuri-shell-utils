# yuri-shell-utils
自己心血来潮学习 Linux Shell 脚本时写的一些小工具，用来更方便地维护自己的 NAS。  
A collection of shell utilities crafted for my personal NAS maintenance workflow.  

## gen_checksum.sh
为当前目录（含所有子目录）生成每个文件的 SHA‑256 校验值，并将结果写入隐藏文件 .yuri_check。  
Generate SHA‑256 checksums for every file under the current working directory (pwd). All results are stored in a hidden data file named .yuri_check.  

## checksum.sh
使用已有的 .yuri_check 文件对当前目录下的文件进行校验。  
Verify files using the existing .yuri_check checksum database.