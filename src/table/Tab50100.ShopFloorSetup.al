table 50100 "Shop Floor Setup"
{
    DataClassification = SystemMetadata;
    Caption = 'Shop Floor Setup';
    DrillDownPageId = "Shop Floor Setup";
    LookupPageId = "Shop Floor Setup";

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
            Caption = 'Primary Key';
        }
        field(2; "Shop Floor Employee Nos."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Shop Floor Employee Nos.';
            TableRelation = "No. Series";
        }
        field(3; "Time Card Rounding Precision"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Time Card Rounding Precision';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
            InitValue = 0.0166667;
        }
        field(4; "Default Output UOM"; Code[10])
        {
            DataClassification = CustomerContent;
            Caption = 'Default Output UOM';
            TableRelation = "Unit of Measure";
        }
        field(5; "Quality Test Nos."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Quality Test Nos.';
            TableRelation = "No. Series";
        }
        field(6; "Auto Post Output"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Auto Post Output';
        }
        field(7; "Output Journal Template Name"; Code[10])
        {
            Caption = 'Output Journal Template Name';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin

            end;
        }
        field(8; "Consumption Journal Batch Name"; Code[10])
        {
            Caption = 'Output Journal Template Name';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin

            end;
        }
        field(9; "Auto Clockin on Start Oprtion"; Boolean)
        {
            Caption = 'Auto Clock in on Start Operation';
        }
        field(10; "Auto Clockout on Close Time"; Boolean)
        {
            Caption = 'Auto Clockout on Close Timesheet';
        }
        field(11; "Quality Test Result Nos."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Quality Test Nos.';
            TableRelation = "No. Series";
        }
        field(12; "Quality Assign Nos."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Quality Test Nos.';
            TableRelation = "No. Series";
        }
        field(13; "Setup Activity Code"; code[20])
        {
            TableRelation = "Shop Floor Activity".Code;
        }
        field(14; "Production Activity Code"; code[20])
        {
            TableRelation = "Shop Floor Activity".Code;
        }
        field(15; "Assembly Activity Code"; code[20])
        {
            TableRelation = "Shop Floor Activity".Code;
        }
        field(16; "Restrict Emplye To 1 Timesheet"; Boolean)
        {
            Caption = 'Restrict Employee To 1 Timesheet';
        }
        field(17; "Time Between Shifts"; Decimal)
        {
            Caption = 'Time Between Shifts in (h)';
        }
        field(18; "Operator Activity Code"; Code[20])
        {
            TableRelation = "Shop Floor Activity".Code;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
    end;

    procedure InitSetup()
    begin
        if "Primary Key" = '' then
            "Primary Key" := 'SHOPFLOOR';
    end;
}