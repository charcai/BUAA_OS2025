# OS Lab0 实验报告

> 教师：孙海龙
>
> 姓名：蔡彦恒
>
> 学号：23373381

## 思考题

### Thinking 0.1

Untracked.txt:
```plain
On branch main

No commits yet

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	README.txt
	Untracked.txt

nothing added to commit but untracked files present (use "git add" to track)
```

Stage.txt:
```plain
On branch main

No commits yet

Changes to be committed:
  (use "git rm --cached <file>..." to unstage)
	new file:   README.txt

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	Stage.txt
	Untracked.txt
```

README.txt从 Untracked files 移动到了 Changes to be committed，即从“未跟踪”变为“已暂存”；

Modified.txt:
```plain
On branch main
Changes not staged for commit:
  (use "git add <file>..." to update what will be committed)
  (use "git restore <file>..." to discard changes in working directory)
	modified:   README.txt

Untracked files:
  (use "git add <file>..." to include in what will be committed)
	Modified.txt
	Stage.txt
	Untracked.txt

no changes added to commit (use "git add" and/or "git commit -a")
```
结果和第一次 `add` 之前的 `status` 不一样，因为文件已经被跟踪，但是修改还没有加入暂存区。

### Thinking 0.2
- `add the file`: `git add FILENAME`
- `stage the file`: `git add FILENAME`
- `commit`: `git commit`

### Thinking 0.3
1. 代码文件 `print.c` 被错误删除时，应当使用什么命令将其恢复？
	> `git checkout -- print.c`

2. 代码文件 `print.c` 被错误删除后，执行了 `git rm print.c` 命令，此时应当使用什么命令将其恢复？
	> `git reset HEAD print.c && git checkout -- print.c`

3. 无关文件 `hello.txt` 已经被添加到暂存区时，如何在不删除此文件的前提下将其移出暂存区？
	> `git reset HEAD hello.txt`

### Thinking 0.4
- commit 3 的哈希值：$3ff29d5a6a4571daf7f3107c7afcad0db003403d$
- 回退后，commit 3 整段消失，commit 2 成为新的HEAD
- 第二次回退后，commit 2 整段消失，commit 1成为新的HEAD
- 使用 commit 3 的哈希进行 reset 后，git log输出结果回到三次提交后的原始状态
  
### Thinking 0.5
控制台输出：
```plain
first
```
output.txt 内容：
```plain
third
forth
```

### Thinking 0.6
command:
```shell
#!/bin/bash
touch test
echo 'echo Shell Start...' > test
echo 'echo set a = 1' >> test
echo 'a=1' >> test
echo 'echo set b = 2' >> test
echo 'b=2' >> test
echo 'echo set c = a+b' >> test
echo 'c=$[$a+$b]' >> test
echo 'echo c = $c' >> test
echo 'echo save c to ./file1' >> test
echo 'echo $c>file1' >> test
echo 'echo save b to ./file2' >> test
echo 'echo $b>file2' >> test
echo 'echo save a to ./file3' >> test
echo 'echo $a>file3' >> test
echo 'echo save file1 file2 file3 to file4' >> test
echo 'cat file1>file4' >> test
echo 'cat file2>>file4' >> test
echo 'cat file3>>file4' >> test
echo 'echo save file4 to ./result' >> test
echo 'cat file4>>result' >> test
```

result:
```plain
3
2
1
```

产生这样的结果，因为在 `test` 中，我们分别向 `file1`, `file2`, `file3` 中写入了 $3$, $2$, $1$ 三个数字，并将三个文件合并输出到了 `result` 中。

- `echo echo Shell Start` 与`echo 'echo Shell Start` 效果没有区别，因为输出的都是纯字符串
- `echo echo $c>file1` 与 `echo 'echo $c>file1'` 效果有区别，因为单引号中的变量不会被解析，整个单引号内的内容将被当作普通字符串处理。

### Thinking A.1
答案均为 $PT_{base}$

## 难点分析
1. `Makefile` 中，每一条命令是并列运行的而不是先后运行，需要加上 `.ONESHELL:` 标签
2. `sed`, `awk` 的命令比较复杂，需要记忆
3. `sed` 在 Linux 和 BSD 平台上的指令存在差异

## 实验体会
在 $Lab 0$ 中，我接触并掌握了课程平台的使用方法，新学到了Makefile工具的使用，加强了我对 Git、Shell 的理解，通过实战，增强了对学习OS课程的信心。