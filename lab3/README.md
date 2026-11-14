# Лабораторная работа № 3

**Операционная система:** Ubuntu 26.04.1 LTS (Resolute Raccoon)  
**Пользователь:** `lavalava`  
**Рабочий каталог:** `/home/lavalava/test`

## 2.1. Управление доступом к файлам

### 2.1.1. Создание каталога и файла

От имени обычного пользователя создаем каталог `test` в домашнем каталоге, переходим в него, создаем файл `file` и определяем права доступа.

```bash
mkdir ~/test
cd ~/test
touch file
ls -l file
stat -c '%A %a %U %G' file
umask
```

Права нового файла определяются режимом, с которым он создается, и текущей маской `umask`. Например, при `umask 0022` обычный файл, созданный через `touch`, получает права `644` (`rw-r--r--`). Фактический режим зависит от текущей `umask` и возможных ACL каталога.

### 2.1.2. Запрет доступа к файлу

Запрещаем всем категориям пользователей чтение, запись и исполнение файла, затем пытаемся записать строку и прочитать файл.

```bash
chmod 000 file
ls -l file
printf 'Тестовая строка\n' > file
cat file
```

Режим `000` означает отсутствие всех обычных прав доступа. Для непривилегированного пользователя обе операции с содержимым файла должны завершиться ошибкой `Permission denied`. Владелец по-прежнему может изменить права файла командой `chmod`.

### 2.1.3. Разрешение записи только владельцу

Назначаем права `200` и пытаемся записать и прочитать строку.

```bash
chmod 200 file
ls -l file
printf 'Тестовая строка\n' > file
cat file
```

Режим `200` (`-w-------`) разрешает владельцу запись, но запрещает чтение всем пользователям. Запись должна пройти успешно, чтение — завершиться ошибкой `Permission denied`.

### 2.1.4. Разрешение чтения группе

Предоставляем группе-владельцу право чтения и повторяем попытку прочитать файл.

```bash
chmod g+r file
ls -l file
cat file
```

Получаем режим `240` (`-w-r-----`). Чтение от имени `lavalava` по-прежнему должно быть запрещено: если пользователь является владельцем файла, Linux проверяет биты **владельца**, а не дополнительные права его группы. Для владельца право `r` пока отсутствует.

### 2.1.5. Разрешение чтения владельцу

Добавляем право чтения владельцу и читаем содержимое файла.

```bash
chmod u+r file
ls -l file
cat file
```

Получаем режим `640` (`-rw-r-----`). Теперь владелец файла имеет права чтения и записи, а группа — только чтения. Команда `cat` должна вывести ранее записанную строку.

### 2.1.6. Создание каталога и вложенного файла

Создаем каталог `dir`, записываем строку в `new_file` и просматриваем содержимое каталога.

```bash
mkdir dir
printf 'Содержимое вложенного файла\n' > dir/new_file
ls -l dir
```

Команда `mkdir` создает каталог; перенаправление `>` создает файл и записывает в него строку; `ls -l` показывает содержимое каталога и атрибуты файла.

### 2.1.7. Отмена права исполнения для каталога

Удаляем у всех пользователей право исполнения (`x`) на каталог `dir`, затем пробуем прочитать и удалить вложенный файл.

```bash
chmod a-x dir
ls -ld dir
cat dir/new_file
rm dir/new_file
```

Обе операции над вложенным файлом должны завершиться ошибкой `Permission denied`. Для каталога `x` означает право прохода к объектам внутри него. Удаление файла определяется прежде всего правами `w` и `x` на **родительский каталог**, а не правом записи в сам файл.

Возвращаем владельцу право прохода для дальнейшей работы с каталогом:

```bash
chmod u+x dir
```

### 2.1.8. Попытка смены владельца без прав root

От имени обычного пользователя пытаемся назначить владельцем файла `root`.

```bash
whoami
chown root file
ls -l file
```

Команда `chown` должна завершиться ошибкой `Operation not permitted`. Обычный пользователь не может передавать принадлежащий ему файл другому владельцу без соответствующих привилегий. Владелец файла остается прежним.

### 2.1.9. Права новых файлов только для владельца

Сохраняем текущую маску `umask`, устанавливаем `077`, создаем файл и проверяем его права.

```bash
ORIGINAL_UMASK=$(umask)
umask 077
touch private_file
ls -l private_file
stat -c '%a %A' private_file
```

При обычном создании файла и отсутствии наследуемой ACL ожидаются права `600` (`rw-------`): читать и изменять содержимое может только владелец. Команда `umask` изменяет маску текущей оболочки и запускаемых из нее процессов, а не права уже существующих файлов.

### 2.1.10. Максимальные права по умолчанию

Устанавливаем маску `000`, создаем новый обычный файл и каталог, проверяем их права.

```bash
umask 000
touch public_file
mkdir public_dir
stat -c '%n %a %A' public_file public_dir
```

При отсутствии наследуемой ACL ожидаются права `666` (`rw-rw-rw-`) у файла и `777` (`rwxrwxrwx`) у каталога. Значение `umask 000` **не добавляет** обычному файлу право исполнения: программы `touch` и оболочка при перенаправлении обычно создают файлы с исходными правами `666`.

Чтобы выполнить требование о полном доступе ко **всем** операциям именно с файлом, дополнительно назначаем `777`:

```bash
chmod 777 public_file
stat -c '%a %A' public_file
umask "$ORIGINAL_UMASK"
```

После `chmod` файл имеет права `rwxrwxrwx`. Это отдельное изменение прав после создания; автоматически обеспечить `777` для обычных файлов только с помощью `umask` нельзя. Последняя команда восстанавливает исходную маску (переменная `ORIGINAL_UMASK` сохранена в п. 2.1.9; оба пункта выполняются в одной оболочке).

### 2.1.11. Смена владельца и ограничение чтения от root

Во **втором терминале** запускаем оболочку `root` через `su`, меняем владельца файла `file` и разрешаем чтение только владельцу.

```bash
su -
cd /home/lavalava/test
chown root file
chmod 400 file
ls -l file
exit
```

Команда `chown root file` меняет **только владельца**, не меняя группу-владельца. Поэтому для `file` ожидаются владелец `root`, группа `lavalava` и режим `400` (`-r--------`). Выход из оболочки `root` выполняется командой `exit`.

### 2.1.12. Проверка группового доступа после смены владельца

В **первом терминале** от имени пользователя `lavalava` пытаемся прочитать файл:

```bash
whoami
cat /home/lavalava/test/file
```

Чтение должно завершиться ошибкой `Permission denied`: владелец файла — `root`, группа — `lavalava`, а текущие права `400` не разрешают группе чтение.

Во **втором терминале** снова переходим в оболочку администратора и предоставляем группе право чтения:

```bash
su -
chmod g+r /home/lavalava/test/file
ls -l /home/lavalava/test/file
exit
```

Получаем права `440` (`-r--r-----`). Группа-владелец по-прежнему `lavalava`, поэтому в **первом терминале** выполняем:

```bash
cat /home/lavalava/test/file
```

Теперь чтение должно пройти успешно: пользователь `lavalava` не является владельцем файла, но входит в группу-владельца, имеющую право `r`.

---

**Примечание:** в этом разделе приведены команды и ожидаемое поведение стандартной модели прав Linux. Реальные результаты запуска на виртуальной машине не фиксировались. Значения прав новых объектов предполагают отсутствие дополнительных наследуемых ACL; фактическую `umask` в п. 2.1.1 определяет команда `umask`.

## 2.2. Управление пользователями и группами

Команды этого раздела рассчитаны на **Ubuntu 26.04.1 LTS**, пользователя `lavalava`, имеющего право использовать `sudo`, и на последовательное выполнение заданий. Административные команды запускаются из сеанса `lavalava` через `sudo`; `su - ИМЯ` открывает отдельный пользовательский сеанс. Имена `labuser`, `labuser2`, `testuser` и `testsystem` предполагаются свободными до начала работы.

**Перед выполнением на виртуальной машине:** рекомендуется создать снимок VM. В разделе изменяются системная база пользователей и права на каталоги в `/tmp`. В командах ниже нет подставленных значений UID/GID или выдуманного вывода: фактические числовые идентификаторы присваиваются системой. Пароли вводятся интерактивно и в отчет не записываются.

### 2.2.1. Определение текущего пользователя и его групп

Определяем имя учетной записи, UID, основной GID и дополнительное членство в группах.

```bash
whoami
id
id -u
id -g
id -Gn
```

`whoami` показывает имя текущего пользователя; `id -u` — его UID; `id -g` — основной GID; `id -Gn` — имена всех групп. Для исходного пользователя известны UID `1000`, основной GID `1000` (`lavalava`); среди дополнительных групп присутствует `sudo`. Текущий список следует брать из команды `id`.

### 2.2.2. Записи пользователя и его основной группы

Ищем записи `lavalava` в системных базах учетных записей и групп.

```bash
getent passwd lavalava
grep '^lavalava:' /etc/passwd
id -gn lavalava
getent group "$(id -gn lavalava)"
grep '^lavalava:' /etc/group
```

Поля `/etc/passwd` разделяются двоеточием: `имя:пароль:UID:GID:GECOS:домашний_каталог:оболочка`. Символ `x` в поле пароля означает, что хеш пароля хранится отдельно, обычно в `/etc/shadow`. В `/etc/group` находятся имя группы, ее GID и список **дополнительных** участников; пользователь с этой группой как основной не обязан быть указан в четвертом поле.

### 2.2.3. Создание группы `labgroup`

```bash
sudo groupadd labgroup
getent group labgroup
```

`groupadd` создает группу. В строке `/etc/group` ее числовой GID находится в третьем поле; значение выбирается системой из доступных идентификаторов и заранее не фиксируется.

### 2.2.4. Создание пользователя `labuser`

```bash
sudo useradd -m -U -s /bin/bash labuser
getent passwd labuser
id labuser
ls -ld /home/labuser
```

`-m` создает домашний каталог, `-s /bin/bash` задает оболочку, `-U` создает одноименную основную группу `labuser`. UID и GID смотрим в выводе `id` и `getent`, а не задаем произвольно. Параметр `-U` делает выбор группы-владельца следующих файлов однозначным.

### 2.2.5. Пароль и вход под `labuser`

Сначала задаем пароль пользователя и проверяем его статус:

```bash
sudo passwd labuser
sudo passwd -S labuser
su - labuser
```

После успешного ввода пароля в открывшемся сеансе `labuser` выполняем:

```bash
whoami
id
pwd
exit
```

`su - labuser` создает сеанс с окружением целевого пользователя и переходит в его домашний каталог; `exit` возвращает в исходную оболочку `lavalava`. Пароль при вводе не отображается.

### 2.2.6. Создание файла от имени `labuser`

```bash
sudo -u labuser -- touch /home/labuser/created_by_labuser.txt
sudo ls -l /home/labuser/created_by_labuser.txt
sudo stat -c '%n: %U:%G (%u:%g)' /home/labuser/created_by_labuser.txt
id labuser
```

Новый файл принадлежит пользователю `labuser`. Если у родительского каталога нет бита SGID или специальных правил наследования, группа-владелец файла выбирается по эффективному GID процесса. Благодаря `-U` из пункта 2.2.4 основной группой пользователя является `labuser`.

### 2.2.7. Добавление `labuser` в группу `labgroup`

Чтобы сравнить уже работающий и новый сеансы, **до изменения групп** во втором терминале открываем сеанс пользователя и оставляем его активным:

```bash
su - labuser
id
```

В первом терминале (под `lavalava`) добавляем дополнительную группу и проверяем учетную запись:

```bash
sudo usermod -aG labgroup labuser
id labuser
getent group labgroup
```

Во втором терминале, в **старом сеансе `labuser`**, снова запускаем:

```bash
id
exit
su - labuser
id
exit
```

Опция `-aG` добавляет группу, **не заменяя** прочие дополнительные группы. Сведения о членстве сеанса передаются процессу при его создании; запись в `/etc/group` меняется сразу, но набор групп уже запущенных процессов обычно остается прежним. Поэтому старый `id` может не показывать `labgroup`, а новый сеанс должен показывать.

### 2.2.8. Второй пользователь и проверка общей группы

```bash
sudo useradd -m -U -s /bin/bash labuser2
sudo usermod -aG labgroup labuser2
id labuser
id labuser2
getent group labgroup
```

Оба пользователя должны состоять в дополнительной группе `labgroup`. У каждого остается собственная основная группа.

### 2.2.9. Общий каталог `/tmp/lab_shared`

Создаем каталог, назначаем группу-владельца `labgroup` и предоставляем полный доступ владельцу и группе при отсутствии доступа у остальных.

```bash
sudo mkdir /tmp/lab_shared
sudo chown root:labgroup /tmp/lab_shared
sudo chmod 0770 /tmp/lab_shared
ls -ld /tmp/lab_shared

sudo -u labuser -- touch /tmp/lab_shared/probe_labuser
sudo -u labuser2 -- touch /tmp/lab_shared/probe_labuser2
sudo ls -l /tmp/lab_shared
```

Для каталога права `rwx` означают просмотр имен (`r`), изменение списка записей (`w`) и проход по пути (`x`). Оба пользователя могут создавать файлы благодаря членству в `labgroup`. Здесь SGID на каталоге **пока не установлен**; он исследуется отдельно в пункте 2.2.11.

### 2.2.10. Чтение, изменение и удаление чужого файла

Создаем от имени `labuser` обычный файл с предсказуемыми правами `644` и проверяем операции от имени `labuser2`:

```bash
sudo -u labuser -- sh -c 'umask 022; printf "Создано labuser\n" > /tmp/lab_shared/shared.txt'
sudo ls -l /tmp/lab_shared/shared.txt

sudo -u labuser2 -- cat /tmp/lab_shared/shared.txt
sudo -u labuser2 -- sh -c 'printf "Изменение labuser2\n" >> /tmp/lab_shared/shared.txt'
sudo -u labuser2 -- rm -f /tmp/lab_shared/shared.txt
sudo ls -l /tmp/lab_shared
```

При `644` **чтение** `labuser2` разрешено через права `other: r` самого файла (основная группа файла — `labuser`, а не `labgroup`). **Изменение** запрещено, так как у `labuser2` нет права `w` на файл. **Удаление** разрешено: для него необходимы `w` и `x` на родительский каталог `/tmp/lab_shared`, которыми `labuser2` обладает через `labgroup`; sticky bit здесь отсутствует. При других режимах файла результаты чтения и записи могут отличаться.

### 2.2.11. Наследование группы через SGID

```bash
sudo chmod g+s /tmp/lab_shared
ls -ld /tmp/lab_shared

sudo -u labuser -- touch /tmp/lab_shared/sgid_labuser
sudo -u labuser2 -- touch /tmp/lab_shared/sgid_labuser2
sudo ls -l /tmp/lab_shared/sgid_labuser /tmp/lab_shared/sgid_labuser2
```

Установка SGID на каталог с исходными правами `770` дает `2770` (`drwxrws---`). Новые файлы обычно наследуют **группу каталога** `labgroup`, а не основную группу создавшего пользователя. До установки SGID обычные новые файлы получали группы `labuser` и `labuser2` соответственно. SGID не гарантирует группе право **записи** в каждый создаваемый файл: это дополнительно зависит от режима создания, `umask` и ACL.

### 2.2.12. Общий каталог со sticky bit

```bash
sudo mkdir /tmp/lab_sticky
sudo chown root:root /tmp/lab_sticky
sudo chmod 1777 /tmp/lab_sticky
ls -ld /tmp/lab_sticky

sudo -u labuser -- touch /tmp/lab_sticky/from_labuser
sudo -u labuser2 -- touch /tmp/lab_sticky/from_labuser2
ls -l /tmp/lab_sticky

sudo -u labuser2 -- rm -f /tmp/lab_sticky/from_labuser
sudo -u labuser2 -- rm -f /tmp/lab_sticky/from_labuser2
ls -l /tmp/lab_sticky
```

Режим `1777` (`drwxrwxrwt`) позволяет всем пользователям создавать файлы. Бит `t` ограничивает удаление или переименование чужих записей: в обычном случае это может сделать владелец записи, владелец каталога или привилегированный процесс. Поэтому удаление `from_labuser` пользователем `labuser2` должно завершиться ошибкой `Operation not permitted`, а удаление собственного `from_labuser2` — пройти успешно.

### 2.2.13. Блокировка и разблокировка `labuser`

Блокируем пароль и устанавливаем дату истечения **учетной записи** в прошлом. Это проверяет именно запрет входа, а не только смену состояния пароля.

```bash
sudo passwd -l labuser
sudo usermod -e 1 labuser
sudo passwd -S labuser
sudo chage -l labuser
su - labuser
```

Проверку `su - labuser` запускаем из **обычного сеанса `lavalava`**, не из `root`. Из-за истекшего срока действия учетной записи обычный вход должен отклоняться. После проверки снимаем оба ограничения:

```bash
sudo usermod -e -1 labuser
sudo passwd -u labuser
sudo passwd -S labuser
sudo chage -l labuser
su - labuser
```

После успешного входа выполняем `exit`. `passwd -l` блокирует **пароль** (но не обязательно вход, например, по отдельному SSH-ключу); `usermod -e 1` дополнительно задает дату окончания действия **учетной записи** (в прошлом). Значение `-e -1` снимает срок окончания. Вход через `su` из `root` не подходит для проверки парольной блокировки, потому что может не требовать ввода пароля.

### 2.2.14. Срок действия пароля

```bash
sudo chage -l labuser
sudo chage -d 0 labuser
sudo chage -l labuser
```

`chage -l` показывает срок действия пароля и параметры его старения. `chage -d 0` устанавливает дату последней смены пароля в нулевой день отсчета: при следующей **парольной аутентификации** система должна потребовать сменить пароль. Проверять следует по обновленному выводу `chage -l` (признак необходимости смены пароля); если дополнительно выполняется `su - labuser`, потребуется интерактивно назначить новый пароль.

### 2.2.15. Смена и восстановление оболочки пользователя

```bash
getent passwd labuser | cut -d: -f7
sudo usermod -s /bin/sh labuser
getent passwd labuser
sudo usermod -s /bin/bash labuser
getent passwd labuser
```

Команда `usermod -s` меняет седьмое поле записи `/etc/passwd`. В качестве временной оболочки используется `/bin/sh`, затем восстанавливается исходная `/bin/bash`, установленная в пункте 2.2.4.

### 2.2.16. Удаление пользователя с сохранением домашнего каталога

Создаем файл в домашнем каталоге `labuser2`, фиксируем владельца и удаляем **только учетную запись**:

```bash
sudo -u labuser2 -- touch /home/labuser2/preserved.txt
sudo stat -c '%n: %U:%G (%u:%g)' /home/labuser2/preserved.txt
sudo userdel labuser2
getent passwd labuser2
sudo ls -ldn /home/labuser2
sudo ls -ln /home/labuser2
sudo stat -c '%n: %U:%G (%u:%g)' /home/labuser2/preserved.txt
```

`userdel` без `-r` не удаляет домашний каталог и содержащиеся в нем файлы. Идентификаторы владельцев хранятся численно; после удаления записи пользователя имя `labuser2` больше не разрешается и в выводе отображается **UID**, пока этот UID не будет снова присвоен кому-либо. Судьба одноименной пользовательской группы зависит от политики удаления групп; если группа тоже удалена, вместо ее имени показывается числовой GID. Команда `getent passwd labuser2` после удаления должна не находить запись (ненулевой код завершения).

### 2.2.17. Системные учетные записи в `/etc/passwd`

```bash
less /etc/passwd
awk -F: '$3 != 0 && $3 < 1000 && ($7 ~ /\/nologin$/ || $7 ~ /\/false$/) {printf "%-20s UID=%-6s GID=%-6s HOME=%-25s SHELL=%s\n", $1, $3, $4, $6, $7}' /etc/passwd | head -n 10
getent passwd lavalava
```

Второй вызов отбирает **примеры** учетных записей с системными UID и оболочками, обычно запрещающими интерактивный вход. Для каждой видны UID, GID, домашний каталог и оболочка; конкретные имена зависят от установленных служб. В отличие от них, обычный пользователь `lavalava` имеет UID `1000`, пользовательский домашний каталог и интерактивную оболочку. Сам по себе UID ниже 1000 не доказывает, что запись принадлежит конкретной службе: назначение уточняется по ее имени и назначению пакета.

### 2.2.18. Диапазоны UID обычных и системных пользователей

```bash
grep -E '^[[:space:]]*(UID_MIN|UID_MAX|SYS_UID_MIN|SYS_UID_MAX)[[:space:]]+' /etc/login.defs
awk -F: '{printf "%-20s UID=%-6s GID=%-6s\n", $1, $3, $4}' /etc/passwd
```

`UID_MIN` и `UID_MAX` задают диапазон по умолчанию для обычных пользователей, `SYS_UID_MIN` и `SYS_UID_MAX` — для системных записей, создаваемых инструментами семейства `useradd`. Числа следует прочитать из установленного `/etc/login.defs`; отдельные служебные и ранее созданные учетные записи могут находиться вне этих диапазонов, а UID `0` зарезервирован для `root`. Сопоставляем диапазоны с фактическими UID из `/etc/passwd`.

### 2.2.19. Обычный и системный пользователи

```bash
sudo useradd -m -U -s /bin/bash testuser
sudo passwd testuser
sudo useradd -r -M -U -s /usr/sbin/nologin testsystem

getent passwd testuser
getent passwd testsystem
id testuser
id testsystem
ls -ld /home/testuser
ls -ld /home/testsystem
```

`testuser` создается как обычный пользователь с домашним каталогом и интерактивной оболочкой. Пароль устанавливается для последующих проверок входа (пункты 2.2.22–2.2.25). `-r` создает системную учетную запись в системном диапазоне UID/GID, `-M` явно запрещает создание домашнего каталога, `nologin` запрещает обычный интерактивный вход. В `/etc/passwd` путь домашнего каталога может быть указан, даже если каталога физически нет; последняя команда в этом случае ожидаемо сообщает об отсутствии пути.

### 2.2.20. Системный пользователь с явным созданием домашнего каталога

```bash
sudo userdel testsystem
# Если одноименная группа сохранилась, удаляем только эту тестовую группу:
if getent group testsystem >/dev/null; then sudo groupdel testsystem; fi

sudo useradd -r -m -U -s /usr/sbin/nologin testsystem
getent passwd testsystem
id testsystem
ls -ld /home/testsystem
```

При создании системного пользователя `useradd -r` домашний каталог обычно не создается, даже если `CREATE_HOME=yes`. Явная опция `-m` предписывает создать каталог, поэтому теперь `/home/testsystem` должен существовать. `-U` сохраняет одинаковую схему основной группы для сопоставления. Удаление в этом пункте не затрагивает других пользователей.

### 2.2.21. Оболочки `nologin` и `false`

```bash
grep -E '/(nologin|false)$' /etc/passwd
readlink -f /usr/sbin/nologin
readlink -f /bin/false
ls -l /usr/sbin/nologin /bin/false
```

`/usr/sbin/nologin` — программа, которая отклоняет интерактивный вход и обычно выводит соответствующее сообщение; `/bin/false` — команда, немедленно завершающаяся с ненулевым кодом и обычно без пояснений. На системах с объединенными каталогами `/usr` путь `/bin/false` может разрешаться в `/usr/bin/false`. Реальные полные пути проверяются через `readlink -f`.

### 2.2.22. Запрет интерактивного входа через `nologin`

```bash
sudo usermod -s /usr/sbin/nologin testuser
getent passwd testuser
su - testuser
sudo -u testuser -- id
```

Переключение `su - testuser` выполняем **из сеанса `lavalava`** с паролем `testuser` (он задан в п. 2.2.19). После проверки учетной записи программа `nologin` должна завершить попытку запуска пользовательской оболочки. Команда `sudo -u testuser -- id` запускает **непосредственно `id`**, не используя установленную login-оболочку, и потому может успешно отработать. Это демонстрирует различие между запретом интерактивной оболочки и возможностью выполнять отдельный процесс с правами пользователя.

### 2.2.23. Запрет входа через `/bin/false`

```bash
sudo usermod -s /bin/false testuser
getent passwd testuser
su - testuser
echo "Код завершения su: $?"
```

В отличие от `nologin`, программа `false` обычно завершается молча с ненулевым кодом. Из-за этого сеанс не открывается, но подробного сообщения о запрете входа не появляется. Последняя команда показывает код завершения именно предыдущего `su`.

### 2.2.24. Восстановление обычной оболочки

```bash
sudo usermod -s /bin/bash testuser
getent passwd testuser
su - testuser
```

После успешного входа в сеансе `testuser` проверяем:

```bash
whoami
pwd
exit
```

В `/etc/passwd` вновь указана `/bin/bash`; пользователь снова может открыть обычную интерактивную оболочку.

### 2.2.25. Исполняемый файл вместо командной оболочки

```bash
ls -l /usr/bin/id
sudo usermod -s /usr/bin/id testuser
getent passwd testuser
su - testuser
```

`/usr/bin/id` — существующий исполняемый файл, но не командная оболочка. При попытке входа `su` запускает указанную программу вместо shell: `id` выводит идентификаторы пользователя и завершается, не предоставляя интерактивного командного сеанса. Назначение произвольного исполняемого файла не превращает его в полноценную оболочку.

Восстанавливаем исходные настройки:

```bash
sudo usermod -s /bin/bash testuser
getent passwd testuser
```

---

**Примечание к разделу 2.2.1–2.2.25:** показаны воспроизводимые команды и теоретически ожидаемые результаты для стандартных файловых прав и механизмов учета пользователей Linux. Они не выдаются за реально выполненные эксперименты. Результаты парольной аутентификации и доступность каталогов также могут зависеть от локальной конфигурации PAM, ACL и параметров файловой системы.

**Справочная документация:** [Ubuntu 26.04 — useradd](https://manpages.ubuntu.com/manpages/resolute/man8/useradd.8.html), [usermod](https://manpages.ubuntu.com/manpages/resolute/man8/usermod.8.html), [su](https://manpages.ubuntu.com/manpages/resolute/man1/su.1.html), [userdel](https://manpages.ubuntu.com/manpages/resolute/man8/userdel.8.html), [login.defs](https://manpages.ubuntu.com/manpages/resolute/man5/login.defs.5.html), [Ubuntu Server: управление пользователями](https://ubuntu.com/server/docs/how-to/security/user-management/), [особенности sudo-rs](https://ubuntu.com/server/docs/reference/other-tools/sudo-rs/).
### 2.2.26. Создание системной и обычной групп

Создаем системную группу `testsystemgroup` и обычную группу `testgroup`, не назначая GID вручную.

```bash
sudo groupadd -r testsystemgroup
sudo groupadd testgroup
getent group testsystemgroup
getent group testgroup
```

Ключ `-r` выбирает GID из системного диапазона (`SYS_GID_MIN`–`SYS_GID_MAX`); без него `groupadd` использует диапазон обычных групп (`GID_MIN`–`GID_MAX`). Конкретные GID зависят от уже занятых идентификаторов.

### 2.2.27. Сопоставление GID с диапазонами из `login.defs`

```bash
grep -E '^[[:space:]]*(GID_MIN|GID_MAX|SYS_GID_MIN|SYS_GID_MAX)[[:space:]]+' /etc/login.defs
getent group testsystemgroup
getent group testgroup
getent group testsystemgroup | cut -d: -f3
getent group testgroup | cut -d: -f3
```

Сравниваем третье поле записи каждой группы с диапазонами из `/etc/login.defs`: для `testsystemgroup` GID должен входить в системный диапазон, для `testgroup` — в обычный. Если какой-либо параметр отсутствует в файле, соответствующее значение определяется значением по умолчанию программы, а не вымышленным числом из отчета.

### 2.2.28. Системный пользователь `serviceuser`

Создаем системного пользователя с основной группой `testsystemgroup`, без домашнего каталога и с запретом интерактивной оболочки.

```bash
sudo useradd -r -M -g testsystemgroup -s /usr/sbin/nologin serviceuser
getent passwd serviceuser
id serviceuser
getent group testsystemgroup
```

`-r` запрашивает системный UID, `-M` запрещает физическое создание домашнего каталога, `-g` назначает указанную существующую группу основной, а `-s` записывает путь к `nologin` в поле оболочки. В `/etc/passwd` домашний **путь** может присутствовать, даже если соответствующий каталог не создавался.

### 2.2.29. Проверка административной команды от `testuser`

`testuser` создан в пункте 2.2.19 с паролем, а его оболочка `/bin/bash` восстановлена в пункте 2.2.25. Убеждаемся, что пользователь не состоит в административной группе и пока не имеет специально назначенных правил `sudo`.

```bash
id testuser
su - testuser
```

В сеансе `testuser`:

```bash
whoami
sudo id
exit
```

При отсутствии разрешений в `sudoers` попытка `sudo id` должна быть отклонена. Это отличается от вызова `sudo -u testuser id` **из сеанса администратора**: во втором случае полномочия проверяются у администратора, а не у `testuser`.

### 2.2.30. Разрешение через `sudoers` только команды `id`

Администратор редактирует отдельный файл правил через `visudo`, не меняя напрямую основной `/etc/sudoers`. Убеждаемся, что исполняемый файл `id` действительно имеет ожидаемый путь.

```bash
command -v id
sudo visudo -f /etc/sudoers.d/lab3-testuser
```

В редакторе указываем **одну строку** (если `command -v id` вернул `/usr/bin/id`):

```sudoers
testuser ALL=(root) /usr/bin/id
```

Сохраняем файл и проверяем корректность правил:

```bash
sudo visudo -c
sudo ls -l /etc/sudoers.d/lab3-testuser
su - testuser
```

В новом сеансе `testuser`:

```bash
sudo -k
sudo /usr/bin/id
sudo /usr/bin/whoami
exit
```

Команда `id` должна выполниться от `root` (UID `0`), а `whoami` через `sudo` должна быть запрещена. Правило ограничивает **исполняемую команду**, а не все действия пользователя. Разрешение не содержит `NOPASSWD`, поэтому `sudo` может запросить пароль `testuser`. Путь в правиле должен совпадать с реальным путем исполняемого файла; если `command -v id` вернул другой путь, используем его и в правиле, и при проверке.

### 2.2.31. Разрешение двух отдельных команд

Снова открываем тот же файл через `visudo`:

```bash
command -v whoami
sudo visudo -f /etc/sudoers.d/lab3-testuser
```

**Заменяем**, а не дописываем к старому правилу, его содержимое следующей строкой (при стандартных путях `/usr/bin/id` и `/usr/bin/whoami`):

```sudoers
testuser ALL=(root) /usr/bin/id, /usr/bin/whoami
```

Проверяем синтаксис и запускаем тесты:

```bash
sudo visudo -c
su - testuser
```

В сеансе `testuser`:

```bash
sudo -k
sudo /usr/bin/id
sudo /usr/bin/whoami
sudo /usr/bin/ls /root
exit
```

Первые две команды разрешены; `sudo /usr/bin/ls /root` должен быть отклонен, так как `ls` не указан в правиле. Указываем в `sudoers` реальные абсолютные пути команд, определенные командами `command -v`.

### 2.2.32. Назначение прав через группу `testadmins`

Сначала убираем **персональное** разрешение из пунктов 2.2.30–2.2.31: иначе после удаления пользователя из группы невозможно будет корректно проверить утрату его прав.

```bash
sudo rm /etc/sudoers.d/lab3-testuser
sudo groupadd testadmins
sudo visudo -f /etc/sudoers.d/lab3-testadmins
```

В новом файле создаем правило (для установленного пути `id`):

```sudoers
%testadmins ALL=(root) /usr/bin/id
```

`%` перед именем означает группу, а не отдельного пользователя. Проверяем правило и включаем `testuser` в группу:

```bash
sudo visudo -c
sudo usermod -aG testadmins testuser
id testuser
su - testuser
```

В **новом** сеансе `testuser`:

```bash
id
sudo -k
sudo /usr/bin/id
sudo /usr/bin/whoami
exit
```

Первая команда `sudo /usr/bin/id` должна быть разрешена, а `sudo /usr/bin/whoami` — запрещена. Теперь удаляем дополнительное членство:

```bash
sudo gpasswd -d testuser testadmins
id testuser
su - testuser
```

В очередном **новом** сеансе `testuser`:

```bash
id
sudo -k
sudo /usr/bin/id
exit
```

После выхода из группы `sudo /usr/bin/id` должен быть отклонен. Уже открытые ранее пользовательские сеансы могут сохранять старый набор групп, поэтому для обеих проверок используется новый `su - testuser`. Созданное правило можно оставить для пустой группы `testadmins`: без членов группы оно не выдает полномочия `testuser`.

---

**Подготовка к пунктам 2.2.33–2.2.43.** Далее меняются параметры создания пользователей и групп. Выполнять эти опыты нужно только на учебной виртуальной машине, желательно после создания снимка. Менять существующие служебные UID/GID, основную группу `lavalava` и стандартные правила `sudo` не требуется. При редактировании `/etc/login.defs` сохраняем уникальность имен параметров: если строка закомментирована или отсутствует, активируем либо добавляем **одну** строку, а не создаем несколько конфликтующих определений. Числа в примерах ниже — **предлагаемые тестовые диапазоны**; перед применением проверяем их свободность. Они не объявляются текущими настройками конкретной VM.

### 2.2.33. Изучение параметров `/etc/login.defs`

**Перед началом изменений** создаем исходные копии обоих конфигурационных файлов, которые понадобятся в опытах:

```bash
sudo cp -a /etc/login.defs /etc/login.defs.lab3.backup
sudo cp -a /etc/default/useradd /etc/default/useradd.lab3.backup

less /etc/login.defs
sudo useradd -D
grep -E '^[[:space:]]*(UID_MIN|UID_MAX|SYS_UID_MIN|SYS_UID_MAX|GID_MIN|GID_MAX|SYS_GID_MIN|SYS_GID_MAX|CREATE_HOME|UMASK|HOME_MODE|USERGROUPS_ENAB)[[:space:]]+' /etc/login.defs
```

`useradd` учитывает диапазоны UID/GID, создание домашнего каталога, его права доступа и настройки срока действия пароля. `groupadd` использует диапазоны обычных и системных GID. Дополнительно значения оболочки и базового каталога новых пользователей задаются файлом `/etc/default/useradd` (`useradd -D`). Не все параметры `/etc/login.defs` относятся к каждой команде: например, часть настроек входа обрабатывается PAM.

### 2.2.34. Влияние `UID_MIN` на обычного пользователя

Проверяем действующие границы и убеждаемся, что предложенный участок `30000–30010` не занят. Если он занят, выбираем другой свободный участок **в пределах текущего `UID_MAX`**.

```bash
grep -E '^[[:space:]]*(UID_MIN|UID_MAX)[[:space:]]+' /etc/login.defs
getent passwd | awk -F: '$3 >= 30000 && $3 <= 30010 {print $1, $3}'
```

При свободном участке и `UID_MAX >= 30010` временно меняем в `/etc/login.defs` параметр на `UID_MIN 30000` (не меняем `UID_MAX`):

```bash
sudo nano /etc/login.defs
# В файле: UID_MIN 30000
sudo useradd -M -U configuser1
id configuser1
getent passwd configuser1
```

Новый UID должен выбираться из допустимого диапазона, начиная с измененной нижней границы, с учетом уже занятых UID. Точное число фиксируется по `id`. Удаляем тестовую запись и восстанавливаем первоначальную конфигурацию:

```bash
sudo userdel configuser1
if getent group configuser1 >/dev/null; then sudo groupdel configuser1; fi
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
grep -E '^[[:space:]]*(UID_MIN|UID_MAX)[[:space:]]+' /etc/login.defs
```

### 2.2.35. Диапазон `SYS_UID_MIN`–`SYS_UID_MAX` и порядок назначения UID

Для примера используем `800–820` **только при условии**, что ни один UID из участка не занят. Если в нем есть системные записи, выбираем иной свободный участок в системной области, не пересекающийся с обычными UID.

```bash
grep -E '^[[:space:]]*(UID_MIN|SYS_UID_MIN|SYS_UID_MAX)[[:space:]]+' /etc/login.defs
getent passwd | awk -F: '$3 >= 800 && $3 <= 820 {print $1, $3}'
```

После проверки задаем в `/etc/login.defs`:

```text
SYS_UID_MIN 800
SYS_UID_MAX 820
```

```bash
sudo nano /etc/login.defs
sudo useradd -r -M -g testsystemgroup -s /usr/sbin/nologin sysconfig1
sudo useradd -r -M -g testsystemgroup -s /usr/sbin/nologin sysconfig2
sudo useradd -r -M -g testsystemgroup -s /usr/sbin/nologin sysconfig3

id -u sysconfig1
id -u sysconfig2
id -u sysconfig3
getent passwd sysconfig1 sysconfig2 sysconfig3
```

Сравниваем полученные три UID и их порядок. Системные учетные записи используют `SYS_UID_*`, а не `UID_*`; направление выделения идентификаторов устанавливаем по реальному выводу, не назначая числа заранее. Основная группа у всех трех явно задана, чтобы не создавать дополнительные тестовые группы.

```bash
for u in sysconfig1 sysconfig2 sysconfig3; do sudo userdel "$u"; done
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
```

### 2.2.36. Влияние диапазона `GID_MIN`–`GID_MAX`

Сначала изучаем действующий диапазон и проверяем свободность предлагаемого участка `35000–35010`. Если он занят, выбираем другой свободный участок в разрешенном диапазоне обычных GID.

```bash
grep -E '^[[:space:]]*(GID_MIN|GID_MAX)[[:space:]]+' /etc/login.defs
getent group | awk -F: '$3 >= 35000 && $3 <= 35010 {print $1, $3}'
```

При допустимом участке временно задаем `GID_MIN 35000` (при необходимости аналогично выбираем другую свободную границу, не превышающую `GID_MAX`):

```bash
sudo nano /etc/login.defs
# В файле: GID_MIN 35000
sudo groupadd configgroup1
getent group configgroup1
```

Новый GID группы должен находиться в диапазоне для обычных групп; его реальное значение определяется по третьему полю `getent group`. По окончании опыта:

```bash
sudo groupdel configgroup1
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
```

### 2.2.37. Системные GID и порядок их выдачи

Проверяем, свободен ли предложенный системный участок `850–860`:

```bash
grep -E '^[[:space:]]*(SYS_GID_MIN|SYS_GID_MAX|GID_MIN)[[:space:]]+' /etc/login.defs
getent group | awk -F: '$3 >= 850 && $3 <= 860 {print $1, $3}'
```

Если участок занят, подбираем другой свободный системный диапазон. Временно изменяем в `/etc/login.defs` значения:

```text
SYS_GID_MIN 850
SYS_GID_MAX 860
```

```bash
sudo nano /etc/login.defs
sudo groupadd -r sysgroup1
sudo groupadd -r sysgroup2
sudo groupadd -r sysgroup3
getent group sysgroup1 sysgroup2 sysgroup3
```

Сравниваем три GID и последовательность их назначения. Ключ `-r` необходим для исследования именно системного диапазона.

```bash
for g in sysgroup1 sysgroup2 sysgroup3; do sudo groupdel "$g"; done
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
```

### 2.2.38. Параметр `CREATE_HOME` для обычных пользователей

Определяем, существует ли активная настройка `CREATE_HOME`. Если строка отсутствует, это не повод считать ее значение `yes`: смотрим семантику по `man login.defs` и `man useradd`.

```bash
grep -nE '^[[:space:]]*#?[[:space:]]*CREATE_HOME[[:space:]]+' /etc/login.defs
man 5 login.defs
```

С помощью `sudo nano /etc/login.defs` устанавливаем **одну активную строку** `CREATE_HOME yes`. Создаем обычного пользователя, **не указывая `-m` или `-M`**:

```bash
sudo nano /etc/login.defs
# В файле: CREATE_HOME yes
sudo useradd -U -s /bin/bash homeuser1
getent passwd homeuser1
ls -ld /home/homeuser1
```

При `CREATE_HOME yes` каталог должен быть создан автоматически. Затем в том же файле меняем значение на `CREATE_HOME no` и повторяем создание:

```bash
sudo nano /etc/login.defs
# В файле: CREATE_HOME no
sudo useradd -U -s /bin/bash homeuser2
getent passwd homeuser2
ls -ld /home/homeuser2
```

Второй `ls` должен сообщить, что каталога нет, хотя в `/etc/passwd` путь `/home/homeuser2` будет записан. Возвращаем исходную конфигурацию и удаляем учебные учетные записи. Для пользователя с созданным домашним каталогом используем `-r`, для второго — обычное удаление:

```bash
sudo userdel -r homeuser1
sudo userdel homeuser2
for g in homeuser1 homeuser2; do
  if getent group "$g" >/dev/null; then sudo groupdel "$g"; fi
done
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
```

### 2.2.39. Применение `CREATE_HOME` к системным пользователям

Временно включаем `CREATE_HOME yes`, затем создаем двух системных пользователей: без `-m` и с явным `-m`.

```bash
sudo nano /etc/login.defs
# В файле: CREATE_HOME yes
sudo useradd -r -g testsystemgroup -s /usr/sbin/nologin syshome1
getent passwd syshome1
ls -ld /home/syshome1

sudo useradd -r -m -g testsystemgroup -s /usr/sbin/nologin syshome2
getent passwd syshome2
ls -ld /home/syshome2
```

Значение `CREATE_HOME` **не распространяется на системные учетные записи**: `syshome1` не получает физический домашний каталог автоматически, а для `syshome2` ключ `-m` создает его. Ошибка `ls` для первого пути здесь ожидаема. Оба пользователя имеют основную группу `testsystemgroup`.

```bash
sudo userdel syshome1
sudo userdel -r syshome2
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
```

### 2.2.40. Параметры `UMASK` и `HOME_MODE`

Проверяем активные значения и создаем первый домашний каталог для сравнения:

```bash
grep -E '^[[:space:]]*(UMASK|HOME_MODE)[[:space:]]+' /etc/login.defs
sudo useradd -m -U -s /bin/bash modeuser1
stat -c '%n: %a (%A)' /home/modeuser1
```

Затем **временно** задаем через `sudo nano /etc/login.defs` для демонстрации приоритета `HOME_MODE`:

```text
UMASK 077
HOME_MODE 0750
```

Если `HOME_MODE` уже присутствует, заменяем существующее значение; если нет — добавляем одну активную строку. `UMASK` тоже должна иметь ровно одно активное определение.

```bash
sudo nano /etc/login.defs
sudo useradd -m -U -s /bin/bash modeuser2
stat -c '%n: %a (%A)' /home/modeuser1 /home/modeuser2
```

Второй домашний каталог должен получить права `750` (`rwxr-x---`), поскольку `HOME_MODE` непосредственно задает режим домашнего каталога и имеет приоритет над `UMASK`. Если удалить/закомментировать `HOME_MODE`, то при `UMASK 077` домашний каталог обычно создается с правами `700`. Права уже существующего каталога `modeuser1` при изменении настроек не меняются. Удаляем созданные каталоги и учетные записи, затем возвращаем исходный файл:

```bash
sudo userdel -r modeuser1
sudo userdel -r modeuser2
for g in modeuser1 modeuser2; do
  if getent group "$g" >/dev/null; then sudo groupdel "$g"; fi
done
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
```

### 2.2.41. Параметр `USERGROUPS_ENAB`

Определяем исходное значение и затем сравниваем два случая **без** явного задания основной группы (`-g`, `-N` и `-U` не используем):

```bash
grep -nE '^[[:space:]]*#?[[:space:]]*USERGROUPS_ENAB[[:space:]]+' /etc/login.defs
sudo useradd -D | grep '^GROUP='
```

Временно устанавливаем `USERGROUPS_ENAB yes`:

```bash
sudo nano /etc/login.defs
# В файле: USERGROUPS_ENAB yes
sudo useradd -M uguser1
id uguser1
getent group uguser1
```

При `yes` по умолчанию создается одноименная основная группа `uguser1`. Теперь заменяем строку на `USERGROUPS_ENAB no`:

```bash
sudo nano /etc/login.defs
# В файле: USERGROUPS_ENAB no
sudo useradd -M uguser2
id uguser2
getent group uguser2
```

При `no` группа `uguser2` автоматически не создается, а основной становится группа из `GROUP` в `/etc/default/useradd` (на типичной Ubuntu это может быть группа `users`; точное имя определяем по GID). Если `getent group uguser2` не находит запись, это ожидаемо. Удаляем пользователей после восстановления конфигурации:

```bash
sudo cp -a /etc/login.defs.lab3.backup /etc/login.defs
sudo userdel uguser1
sudo userdel uguser2
for g in uguser1 uguser2; do
  if getent group "$g" >/dev/null; then sudo groupdel "$g"; fi
done
```

### 2.2.42. Изменение оболочки новых пользователей по умолчанию

Настройка оболочки новых пользователей задается параметром `SHELL` в `/etc/default/useradd`, а не в `/etc/login.defs`. Просматриваем действующие параметры:

```bash
sudo useradd -D
sudo grep -E '^SHELL=' /etc/default/useradd
```

Устанавливаем оболочку по умолчанию `/bin/bash` (если она уже используется, берем для эксперимента `/bin/sh`) и создаем пользователя **без параметра `-s`**:

```bash
sudo useradd -D -s /bin/bash
sudo useradd -M -U defaultuser1
getent passwd defaultuser1
getent passwd defaultuser1 | cut -d: -f7
```

Если исходной оболочкой уже была `/bin/bash`, вместо первой команды выполняем `sudo useradd -D -s /bin/sh`, чтобы результат изменения был виден. Седьмое поле `/etc/passwd` должно соответствовать новому значению `SHELL`. Убираем тестовую запись и восстанавливаем **все** первоначальные параметры `useradd -D` из резервной копии:

```bash
sudo userdel defaultuser1
if getent group defaultuser1 >/dev/null; then sudo groupdel defaultuser1; fi
sudo cp -a /etc/default/useradd.lab3.backup /etc/default/useradd
sudo useradd -D
```

### 2.2.43. Изменение базового каталога для новых пользователей

Настройка базового каталога хранится в параметре `HOME` файла `/etc/default/useradd` и отображается через `useradd -D`. Значение изменяется командой `useradd -D -b`, а не правкой `CREATE_HOME`.

```bash
sudo useradd -D
sudo mkdir -p /srv/lab3-homes
sudo useradd -D -b /srv/lab3-homes
sudo useradd -m -U defaultuser2

getent passwd defaultuser2
getent passwd defaultuser2 | cut -d: -f6
ls -ld /srv/lab3-homes/defaultuser2
```

Если не указывать `-d`, путь домашнего каталога формируется как `HOME/имя_пользователя`. Поэтому для этого эксперимента ожидается `/srv/lab3-homes/defaultuser2`. Ключ `-m` нужен лишь для физического создания каталога, он не задает его базовый путь.

```bash
sudo userdel -r defaultuser2
if getent group defaultuser2 >/dev/null; then sudo groupdel defaultuser2; fi
sudo cp -a /etc/default/useradd.lab3.backup /etc/default/useradd
sudo useradd -D
sudo rmdir /srv/lab3-homes
```

`rmdir` удалит **только пустой** тестовый базовый каталог. Если он использовался до начала работы либо содержит другие файлы, команда не удалит его содержимое, и его нужно оставить нетронутым.

---

## Итоговые замечания

В работе рассмотрены права доступа к файлам и каталогам, создание пользователей и групп, ограничения `sudoers`, настройка системных и обычных идентификаторов, а также параметры регистрации новых учетных записей. Для защиты необходимо продемонстрировать историю действительно выполненных команд и выполнить дополнительные задания преподавателя: по исходному ТЗ одного отчета недостаточно.

### Восстановление конфигурации и контроль

После экспериментов с `/etc/login.defs` и `/etc/default/useradd` убеждаемся, что файлы совпадают с исходными копиями:

```bash
sudo cmp /etc/login.defs /etc/login.defs.lab3.backup
sudo cmp /etc/default/useradd /etc/default/useradd.lab3.backup
sudo visudo -c
```

Команда `cmp` без вывода и с кодом завершения `0` означает идентичность файлов. Оставшееся правило для группы `testadmins` в `/etc/sudoers.d/lab3-testadmins` может быть удалено через `sudo rm /etc/sudoers.d/lab3-testadmins`, когда оно больше не требуется; после этого следует повторить `sudo visudo -c`.
