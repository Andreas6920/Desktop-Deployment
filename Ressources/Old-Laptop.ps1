# List removable drives and select

    # Recursive check if Downloads.z7 exists. If it NOT exists, is must be the old laptop this device is plugged into:


        # Type Name of project "eg. BO"
            # Make a project folder on removable drive

        # Install 7zip
            # Zip 2 month old Documents to Documents.z7
            # Zip 2 month old Downloads to Downloads.z7
            # Zip all desktop to Desktop.z7

        # Export Chrome History

        # Export Outlook 2016 mail Signature
            #$env:username\AppData\Roaming\Microsoft\Signatures


    # Recursive check if Downloads.z7 exists. If exists, is must be the new laptop this device is plugged into:

        # Wait for the deploymentscript to finish

            # Unzip Documents.z7 to documents
            # Unzip Downloads.z7 to downloads
            # Unzip Desktop.z7 to Desktop

        # Import Chrome History

        # Import Outlook 2016 Mail signature

        #$env:username\AppData\Roaming\Microsoft\Signatures




        
