# MediBook 360 – Hospital Appointment, Patient Care & Billing Management System

## Project Overview

MediBook 360 is a Salesforce-based hospital management solution designed to streamline hospital operations, patient appointments, doctor schedules, clinical records, laboratory orders, and billing processes.

The system provides a centralized platform for managing hospital information and improving coordination between front desk staff, clinical staff, and hospital administrators.

## Problem Statement

Traditional hospital management processes often depend on paper records, spreadsheets, and manual communication. These practices can cause appointment scheduling conflicts, delays in patient follow-ups, difficulty accessing laboratory results, billing errors, and challenges in protecting confidential patient information.

MediBook 360 addresses these problems by using Salesforce CRM capabilities to centralize hospital data, automate important workflows, improve access control, and provide management reports.

## Project Objectives

- Centralize hospital, department, doctor, and patient information.
- Manage doctor schedules and patient appointments.
- Prevent overlapping appointments for the same doctor.
- Maintain consultation notes and clinical information.
- Manage laboratory tests and lab orders.
- Generate and track invoices and payments.
- Protect confidential information through Salesforce security.
- Automate appointment and laboratory processes.
- Provide reports and dashboards for hospital management.

## Technology Stack

| Technology | Purpose |
|---|---|
| Salesforce Lightning Experience | User interface |
| Salesforce CRM | Data and process management |
| Custom Objects and Fields | Hospital data model |
| Salesforce Flow Builder | Process automation |
| Apex | Custom business logic |
| Apex Triggers | Appointment validation |
| SOQL | Salesforce data queries |
| Salesforce Reports | Operational reporting |
| Salesforce Dashboards | Management insights |
| VS Code | Development environment |
| Salesforce CLI | Deployment and testing |
| Git and GitHub | Version control and project hosting |

## Salesforce Data Model

The project uses custom Salesforce objects and standard Contact records for patient information.

### Main Objects

1. Hospital
2. Department
3. Doctor
4. Doctor Schedule
5. Appointment
6. Consultation Note
7. Lab Test
8. Lab Order
9. Invoice
10. Invoice Line
11. Payment
12. Contact – used for patient records

### Key Relationships

- Hospital → Department
- Department → Doctor
- Doctor → Doctor Schedule
- Contact (Patient) → Appointment
- Doctor → Appointment
- Appointment → Consultation Note
- Appointment → Lab Order
- Lab Test → Lab Order
- Contact (Patient) → Invoice
- Invoice → Invoice Line
- Invoice → Payment

The relationships use lookup and master-detail fields according to the data ownership and access requirements.

## Main Features

### 1. Hospital and Department Management
- Maintain hospital information.
- Manage departments and department heads.
- Associate doctors with departments.

### 2. Doctor and Schedule Management
- Maintain doctor profiles and specializations.
- Store doctor availability and consultation schedules.
- Associate schedules with doctors and hospitals.

### 3. Appointment Management
- Create and manage patient appointments.
- Associate appointments with patients, doctors, departments, and hospitals.
- Track appointment status and booking details.
- Prevent overlapping appointments for the same doctor using Apex.

### 4. Consultation Management
- Maintain consultation notes.
- Store symptoms, diagnosis, treatment plans, and prescriptions.
- Record follow-up dates.

### 5. Laboratory Management
- Maintain laboratory test information.
- Create lab orders associated with appointments.
- Track sample collection and test result information.

### 6. Billing and Payment Management
- Maintain patient invoices.
- Manage invoice line items.
- Track payment records and outstanding balances.
- Support invoice status and waiver-related information.

## Security Implementation

The project uses Salesforce security features, including:

- Organization-Wide Defaults (OWD).
- Permission Sets for Front Desk and Clinical Staff access.
- Object-level permissions.
- Field-Level Security (FLS).
- Role Hierarchy.
- Sharing Rules.
- Field History Tracking.

These configurations are intended to provide appropriate access to hospital information while protecting sensitive patient and clinical data.

## Automation

The project includes Salesforce Flow automation for:

- Appointment booking status updates.
- Appointment no-show checking.
- Consultation follow-up task creation.
- Lab order sample status initialization.
- Automatic invoice generation (currently pending successful testing).

## Apex Implementation – Double Booking Prevention

An Apex class named `AppointmentBookingHandler` and an Apex trigger named `AppointmentBookingTrigger` are implemented to prevent overlapping appointments for the same doctor.

The logic checks the doctor, appointment date, start time, and end time before allowing an appointment to be saved.

### Apex Test Results

The test class `AppointmentBookingHandlerTest` covers:

- Overlapping appointment rejection.
- Non-overlapping appointment acceptance.

**Latest verified test result:** 2 tests passed, 0 failures.

## Reports and Dashboard

The project includes the following reports:

1. MediBook Appointment Summary
2. MediBook Doctor Workload Report
3. MediBook Lab Orders Report
4. MediBook Pending Invoices Report
5. MediBook Payment & Revenue Report

Dashboard: **MediBook Hospital Management Dashboard**

The dashboard provides an overview of appointment status, doctor workload, payments, pending invoices, and laboratory order status.

## Project Screenshots

Screenshots are stored in the `screen shots` folder.

### Data Model
![MediBook Data Model](screen%20shots/Data%20Model.png)

### Security Configuration
![MediBook Security Configuration](screen%20shots/Security%20Screen%20shot.png)

Additional screenshots of Apex tests, automation, reports, and dashboards can be added as the project evidence is completed.

## Project Structure

```text
MediBook360/
│
├── force-app/
│   └── main/default/
│       ├── classes/
│       ├── triggers/
│       ├── objects/
│       ├── layouts/
│       ├── flows/
│       └── permissionsets/
│
├── config/
├── manifest/
├── scripts/
├── screen shots/
├── .gitignore
├── sfdx-project.json
└── README.md
```

## Setup and Deployment

### Prerequisites

- Salesforce Developer Org.
- Salesforce CLI.
- Visual Studio Code.
- Salesforce Extension Pack.
- Git.

### Steps

1. Clone the repository:

```bash
git clone https://github.com/pallavigolla/MediBook-360.git
```

2. Open the project folder in Visual Studio Code.

3. Authorize your Salesforce org:

```bash
sf org login web --alias MediBook360
```

4. Deploy project metadata:

```bash
sf project deploy start --source-dir force-app/main/default --target-org MediBook360
```

5. Run the Apex test class:

```bash
sf apex run test --class-names AppointmentBookingHandlerTest --target-org MediBook360 --result-format human --wait 10
```

## GitHub Repository

[https://github.com/pallavigolla/MediBook-360](https://github.com/pallavigolla/MediBook-360)

## Project Documentation

- Problem Statement: `MediBook_360_Problem_Statement.docx`
- Implementation Documentation: To be added.
- Project Demo: To be added.

## Future Enhancements

- Complete and test automatic invoice generation.
- Improve appointment availability validation.
- Add patient and doctor notification capabilities.
- Integrate laboratory result imports.
- Enhance management dashboards.
- Add additional user acceptance and security testing.

## Author

**Pallavi Golla**

Salesforce Project: MediBook 360

**Project Domain:** Healthcare Management System
## 📄 Project Documentation

[View MediBook 360 Project Documentation](https://docs.google.com/document/d/1IzhdQnScMCnKMBBwi_PBFeKyklOpy-b3Ot9g0u-lnzM/edit?tab=t.0)
