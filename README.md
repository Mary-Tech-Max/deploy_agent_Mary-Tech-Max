# HOW TO RUN THE SCRIPT

Run the script in the directory it is contained in. 
```shell
bash setup_project.sh
```
You will then be prompted the name of the project you would like to create.
```shell
Enter Project Name: 
```
Then ask you if you would like to update the thresholds in the Helpers/config.json, so if you answer yes it prompts you to enter the new warning threshold and then the new failure threshold.
```shell
Do you want to update the thresholds? (yes/no): yes
Enter new warning threshold: 
Enter new failure threshold: 
```
Then checks if python is installed. If it is installed, displays success it is installed, if not displays warning.

Then checks if the structure is correct or not. If it is correct displays that the structure is valid, if otherwise then displays that the structure is invalid.

Eventually we have a process management which traps an interruption during the process of creating the folder, then creates an archive then compresses it and specifies the archive name then the directory will be deleted.(I placed this at the beginning of my script so that the signal will be trapped if an interruption occurs

# Demo

![Project Preview](screen-recording-2026-08-20-004548_FUvgAvRj-ezgif.com-crop.gif)

## Watch Videos Below
https://github.com/Mary-Tech-Max/deploy_agent_Mary-Tech-Max/blob/main/Screen%20Recording%202026-08-20%20004548.mp4
https://youtu.be/ieL9hdlhtXg?si=P20wivmGUNsXBZDp
