table 50127 "Shop Floor Cue"
{
    Caption = 'Shop Floor Cue';
    DataClassification = ToBeClassified; 
    Access = Internal; 
    DataPerCompany = true;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }
        field(2; "Active Tasks"; Integer)
        {
            Caption = 'Active Tasks';
            CalcFormula = Count("Shop Time Sheet" where(Status = const("In Progress"), "User ID" = field("User ID Filter")));
            FieldClass = FlowField;
            ToolTip = 'Shows the number of tasks you are currently working on.';
        }
        field(3; "Assigned Tasks"; Integer)
        {
            Caption = 'Assigned Tasks';
            CalcFormula = Count("Production Order" where(Status = const(Released), "Assigned User ID" = field("User ID Filter")));
            FieldClass = FlowField;
            ToolTip = 'Shows the number of tasks assigned to you.';
        }
        field(4; "Tasks Completed Today"; Integer)
        {
            Caption = 'Tasks Completed Today';
            CalcFormula = Count("Shop Time Sheet" where(Status = const("Finished"), "Posting Date" = field("Date Filter"), "Employee No." = field("Employee No. Filter")));
            FieldClass = FlowField;
            ToolTip = 'Shows the number of tasks you completed.';
        }
        field(5; "Tasks Approved Today"; Integer)
        {
            Caption = 'Timesheets Submitted Today';
            CalcFormula = Count("Shop Time Sheet" where(Status = const("Closed"), "Posting Date" = field("Date Filter"), "Employee No." = field("Employee No. Filter")));
            FieldClass = FlowField;
            ToolTip = 'Shows the number of tasks you closed today.';
        }
        field(6; "Efficiency"; Decimal)
        {
            Caption = 'Efficiency (%)';
            DecimalPlaces = 0 : 2;
            ToolTip = 'Shows your efficiency as a percentage based on output per hour.';
        }
        field(7; "User ID Filter"; Code[50])
        {
            Caption = 'User ID Filter';
            FieldClass = FlowFilter;
        }
        field(8; "Date Filter"; Date)
        {
            Caption = 'Date Filter';
            FieldClass = FlowFilter;
        }
        field(9; "Employee No. Filter"; Code[20])
        {
            FieldClass = FlowFilter;
            Caption = 'Employee No. Filter';
            TableRelation = "Shop Floor Employee"."Employee No.";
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
        if not IsEmpty then
            Error('The Shop Floor Cue table is limited to a single record for system-wide metrics.');
    end;
}

