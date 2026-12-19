-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- Turn off the Gigabyte RX 9070 XT's RGB LED at login (OpenRGB device 0;
-- static black). The card forgets the setting on power loss.
o.launch_on_start("openrgb -d 0 -m static -c 000000")
