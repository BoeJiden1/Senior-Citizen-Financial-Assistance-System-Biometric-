# Senior Citizen Financial Assistance (Biometric)

An ASP.NET MVC web application for managing senior citizens, financial assistance records, reports, and fingerprint-based verification using a ZKTeco fingerprint scanner.

## Features

- Administrator login and protected application pages
- Senior citizen registration, editing, viewing, and deletion
- Voter ID upload support
- Fingerprint enrollment and verification
- ZKTeco USB scanner integration
- Assistance claim and record management
- Dashboard statistics and monthly reports
- Report export support
- Local SQL Server database using `Database2.mdf`

## Technology stack

- C# and ASP.NET MVC 5
- .NET Framework 4.7.2
- SQL Server LocalDB
- Bootstrap and jQuery
- ZKTeco fingerprint SDK
- Visual Studio 2019 or newer recommended

## Project structure

```text
.
├── CitizenAssistance/
│   ├── CitizenAssistance.sln
│   ├── CitizenAssistance/
│   │   ├── Controllers/       MVC controllers
│   │   ├── Models/            Application models and view models
│   │   ├── Services/          Fingerprint scanner services
│   │   ├── Views/             Razor views
│   │   └── App_Data/          LocalDB database files
│   └── *.sql                  Database setup and sample-data scripts
├── ScannerBridge/
│   ├── ScannerBridge.csproj   Standalone scanner HTTP bridge
│   └── Program.cs
├── Setup-ScannerBridge.ps1    Scanner bridge setup helper
├── START_SCANNER_BRIDGE.bat   Starts the bridge
└── TestScanner.ps1            Scanner connection test
```

## Requirements

1. Windows with Visual Studio and the ASP.NET/.NET Framework development workload.
2. .NET Framework 4.7.2 targeting pack.
3. SQL Server LocalDB.
4. A compatible ZKTeco fingerprint scanner and its native SDK DLLs for biometric features.
5. Visual Studio configured for an x86 build. The included ZKTeco libraries are 32-bit.

## Getting started

### 1. Configure the database

The application includes a LocalDB database at:

```text
CitizenAssistance/CitizenAssistance/App_Data/Database2.mdf
```

Open the solution and verify that the connection strings in the application controllers and `Web.config` point to the database location on your machine. If a fresh database is required, run the appropriate SQL scripts in the `CitizenAssistance` folder using SQL Server Management Studio or Visual Studio:

- `ADD_FINGERPRINT_COLUMNS.sql` — adds fingerprint-related columns when needed
- `INSERT_ADMIN.sql` — inserts the default administrator account
- `CHECK_ADMIN.sql` — checks whether an administrator exists
- `SQLQuery1.sql` — project database/query setup script

The sample administrator credentials inserted by the script are:

```text
Username: admin
Password: admin123
```

Change these credentials before using the application in a real deployment. The current sample SQL stores the password as plain text and is intended for development only.

### 2. Open and build the web application

1. Open `CitizenAssistance/CitizenAssistance.sln` in Visual Studio.
2. Restore NuGet packages if prompted.
3. Select the `CitizenAssistance` web project as the startup project.
4. Select the `x86`/32-bit build configuration.
5. Build and run with IIS Express (`F5`).
6. Sign in at `/Account/Login`.

Without a scanner, the senior-management and assistance-record features can still be explored; fingerprint enrollment and verification require the hardware and SDK setup below.

## Fingerprint scanner setup

The repository contains two scanner integration approaches:

- The web project contains ZKTeco services and native SDK libraries.
- `ScannerBridge` is a standalone console application that exposes scanner operations over `http://localhost:8765/`, allowing the browser application to communicate with the scanner outside IIS Express.

For the bridge workflow:

1. Build `ScannerBridge/ScannerBridge.csproj` for x86/32-bit compatibility.
2. Ensure the required ZKTeco DLLs are available beside the bridge executable.
3. Start the bridge with `START_SCANNER_BRIDGE.bat`, or run the executable as administrator if Windows requires permission to bind the HTTP listener.
4. Keep the bridge console running while using the web application.
5. Use the senior-registration page to enroll a fingerprint, then use the verification page to test matching.

Before building on a different computer, update machine-specific paths in the project and source files. In particular, check the database path in `ScannerBridge/Program.cs`, the SDK reference path in `ScannerBridge/ScannerBridge.csproj`, and the connection strings in the MVC project. The current files contain paths from the original development computer.

More scanner-specific guidance is available in [`SCANNER_BRIDGE_INSTRUCTIONS.md`](SCANNER_BRIDGE_INSTRUCTIONS.md), [`ZKTECO_INTEGRATION_README.md`](ZKTECO_INTEGRATION_README.md), and [`README_START_HERE.md`](README_START_HERE.md).

## Main application areas

After signing in, the application provides pages for:

- Dashboard — summary statistics and recent activity
- Seniors — register and manage senior citizen profiles
- Records — manage assistance records and claim status
- Verification — identify or verify a senior using a fingerprint
- Reports — review and export assistance summaries

## Troubleshooting

- **Build errors involving ZKTeco DLLs:** verify that all native DLLs are present and that the project target is x86.
- **No scanner detected:** reconnect the USB scanner, confirm its driver, restart the bridge, and run `TestScanner.ps1`.
- **Bridge not reachable:** confirm that the bridge is running and listening on port `8765`.
- **Database connection errors:** update the LocalDB connection string to the actual absolute path of `Database2.mdf`.
- **Existing or locked database:** stop IIS Express and the scanner bridge before retrying database changes.

## Security notes

This project is configured as a development application. Before production use, hash administrator passwords, move connection strings and secrets out of source control, authenticate and restrict the scanner bridge, validate uploaded files more strictly, and use HTTPS.

## License

No license is currently specified for this project.
