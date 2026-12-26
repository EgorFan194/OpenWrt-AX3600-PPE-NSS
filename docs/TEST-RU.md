# Приёмка AX3600 на стенде

Повторяйте аппаратные испытания на каждом экземпляре AX3600. Успешная загрузка, параметр модуля и результаты iperf сами по себе не доказывают работу offload. Не сравнивайте абсолютные накопленные значения со стоком. Заводской ID e827124765ee63e85406e3076643170609d9dcdd для этих файлов не подтверждён.

## Подготовка

Начните с чистой конфигурации. В LuCI откройте «Статус → Qualcomm NSS». Изменения счётчиков оценивайте за один и тот же интервал. Если счётчик недоступен, пометьте тест как неподтверждённый.

Подключите один ПК к LAN, сервер iperf3 на отдельной сети WAN и второй сервер в LAN. Например, WAN 192.168.10.2/24, сервер WAN 192.168.10.1/24, LAN 192.168.1.0/24. Исключите посторонний DHCP, VPN, ретрансляторы, SQM, параллельный клиентский трафик. Проверьте согласование Ethernet 1000 Full. Проверьте, что включены flow_offloading и flow_offloading_hw. Дополнительный QCA9887 на ath10k вне проверки NSS. Определяйте устройства по iw dev, iw phy и sysfs, не по номеру radio.

## Снимок по SSH

```sh
ubus call system board
uname -a
cat /proc/mtd
cat /sys/devices/system/cpu/cpufreq/policy0/scaling_available_frequencies
cat /sys/devices/system/cpu/cpufreq/policy0/scaling_cur_freq
cat /sys/module/ath11k/parameters/{nss_offload,frame_mode} 2>/dev/null || grep . /sys/module/ath11k/parameters/*mode /sys/module/ath11k/parameters/nss_offload
/usr/libexec/ax-nss
uci show sqm
/etc/init.d/sqm enabled; echo $?
uci show firewall | grep flow_offloading
iw reg get
iw dev
iw phy
ubus call network.wireless status
bridge link 2>/dev/null || ls /sys/class/net/br-lan/brif/
ethtool lan1
free
logread | grep -Ei 'nss|ecm|ath11k|firmware|dfs|hostapd|dnsmasq'
dmesg | grep -Ei 'nss|ath11k|thermal|oom|reset|timeout|assert|crash'
grep . /sys/class/thermal/thermal_zone*/type /sys/class/thermal/thermal_zone*/temp
grep -Ei 'nss|ppe|edma|crypto|imem|ubi[01]' /sys/kernel/debug/clk/clk_summary
```

6.18 — проверить запуск и фактическую передачу. Дождаться более 120 секунд после старта. При наличии /etc/nss-wifi.pending снять журнал, не удалять автоматически. Наличие только одного активного ядра возможно по архитектуре этого драйвера. Автопереключение частот в этом варианте отсутствует. Не читать wifili_tx, msg_probe, wifili_start в цикле, они инициируют обмен с прошивкой.

```sh
uci show nss-wifi
cat /sys/module/nss_wifi_drv/parameters/firmware
cat /sys/kernel/debug/*.nss/boot
cat /sys/kernel/debug/*.nss/wifili_rx
grep -E '^bound |^node | installed 1 ' /sys/kernel/debug/*.nss/flows | head -40
conntrack -L -f ipv4 | grep -c HW_OFFLOAD
nft list ruleset | grep -E 'flowtable|offload|flow add'
```

## Последовательность и критерии

1. Сохраните снимок на ПК в простое, при нагрузке и после неё. Проверьте кабель и выдачу DHCP по всем LAN. Серверы запускают iperf3 -s. На ПК из LAN выполните iperf3 -c 192.168.10.1 -P 4 -t 60, затем с -R, по 3 раза. Примите NAT только при росте HW_OFFLOAD именно во время теста и подтверждении NAT на WAN. Не запускать измерительный сервер на роутере для этого теста.
2. Установите фактическую страну эксплуатации в LuCI. Создайте раздельные SSID для 2,4 ГГц HE20 и 5 ГГц HE80. Начните с WPA2-PSK CCMP. Затем повторите с WPA3-SAE и обязательным PMF, затем со смешанным WPA2/WPA3. На 5 ГГц повторите с HE160 на допустимом канале. Дождитесь DFS CAC. Командой iw dev ИНТЕРФЕЙС info подтвердите ширину, в station dump проверьте HE-MCS и реальную ширину у совместимого клиента.
3. Для каждой комбинации минимум два разных клиента и по 20 циклов отключения и повторного подключения со сбросом аренды на клиенте. Записывайте время AP-STA-CONNECTED, авторизацию, DHCP DISCOVER/OFFER/REQUEST/ACK для новой аренды, адрес, шлюз, DNS, пинг LAN и WAN. Для продления возможен сокращённый обмен. Предлагаемый порог — 20/20 успешных ассоциаций и DHCP не дольше 10 с после авторизации, без ручного рестарта радио.
4. При первом сбое одновременно наблюдайте logread -f и tcpdump -ni br-lan -e 'arp or udp port 67 or udp port 68'. Повторите на интерфейсе AP, проверьте iw dev ИНТЕРФЕЙС station dump, cat /tmp/dhcp.leases, ip neigh и членство AP в br-lan. Отделите сбой SAE/EAPOL от потери DHCP. Статический адрес допустим лишь для диагностики ARP. Ускоренные пакеты могут быть невидимы tcpdump. Сверяйте с клиентским захватом.
5. Без других Wi-Fi-клиентов повторите трафик из п. 1 по Wi-Fi к LAN и WAN, в обе стороны. Сравните дельты TX/RX WIFILI и vdev, ошибки, drops, потоки и нагрузку CPU. Проверяйте отдельно Wi-Fi→LAN и Wi-Fi→WAN. Для WAN требуйте также подтверждения ускоренного маршрутизируемого потока. Подтвердите IPv6 при наличии маршрута. Проверьте одновременную работу диапазонов, multicast, сон/пробуждение и переподключение.
6. Проведите 5 холодных запусков и 5 обычных перезагрузок. Проверьте повторное подключение, смену канала, wifi reload и 24 часа смешанной нагрузки с хотя бы 8 клиентами. Сохраняйте температурные зоны, частоты, свободную память и ошибки каждую минуту на ПК. Остановить тест при приближении к критическому trip point. Не считать CPU-датчик датчиком NSS без соответствующего имени. Сравните с показаниями MiWiFi в тех же условиях.
7. Для A/B на 6.18 смените только ветку прошивки через uci set nss-wifi.general.firmware='11.4', uci commit nss-wifi и reboot. Для контрольного теста CPU используйте uci set nss-wifi.general.offload='0', uci commit nss-wifi и reboot. Верните 1 и 12.5 тем же способом. Успех только в контрольном режиме означает провал NSS.

Неприемлемы необъяснимые отказы DHCP, зависания, firmware crash, OOM, непрерывный рост ошибок при нормальной нагрузке и отсутствие роста WIFILI при активном клиенте. Форма строки журнала — SHA256, версия FW, часы работы, клиент, диапазон, ширина, защита, попытки/успех, DHCP max, Мбит/с в обе стороны, ΔWIFILI RX/TX, ошибки до/после, ускоренные потоки, температура и итог. Перед передачей журналов удалите личные данные.
