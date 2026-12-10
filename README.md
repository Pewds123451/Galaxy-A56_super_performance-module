
# CPU/GPU
• It applies tweaks to CPU and GPU and forces their government to performance for CPU and Interactive for GPU to ensure smooth experience plus many more tweaks for both CPU AND GPU

# Display

• it applies tweaks to touch and surfaceflinger to ensure smooth touching while scrolling and gaming.

• it sets the min refresh rate and the max refresh rate to 120hz.

# Storage

• It changes the scheduler to none and set the read-ahed to 256kb for sda/sdb/sdc/sdd/sde

•  it changes rq_affinity to 2

# Ram

• set swappnies to 100 to balance between saving ram to Zram and the actual ram so you never ran out of ram.

             ----- Caution -----

This module modifies some thermal settings including raising the thermal trip points limit of the phone from 85c ( stock ) to 95c and also disable TMU on CPU Big core and mid core which will prevent the kernel from turning off the cores when the fixed temp is passed.
