table 50101 "Shop Floor Employee"
{
    DataClassification = CustomerContent;
    Caption = 'Shop Floor Employee';
    DrillDownPageId = "Shop Floor Employees";
    LookupPageId = "Shop Floor Employees";

    fields
    {
        field(1; "No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'No.';
        }
        field(2; Name; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Name';
        }
        field(3; "Employee No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Employee No.';
            TableRelation = Employee;
        }

        field(5; "Role Type"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Role Type';
            OptionMembers = Operator,"Team Leader",Manager;
            OptionCaption = 'Operator,Team Leader,Manager';
        }
        field(6; "User ID"; Code[50])
        {
            DataClassification = EndUserIdentifiableInformation;
            Caption = 'User ID';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
        }
        field(7; "Clock Status"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Clock Status';
            OptionMembers = "Clocked Out","Clocked In","On Break";
            OptionCaption = 'Clocked Out,Clocked In,On Break';
            Editable = false;
        }
        field(8; "Employee Group Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Employee Group Code';
            TableRelation = "Shop Floor Employee Group";
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetEmployeeWorkCenter;
            end;
        }
        field(9; Supervisor; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Shop Floor Employee Group"."Supervisor No." where(Code = field("Employee Group Code")));
        }
        field(10; "Is Active"; Boolean)
        {

        }
        field(11; "Work Center No."; Code[20])
        {

        }
        field(12; "Shift Status"; Enum "Shift Status")
        {

        }
        field(13; "Team Leader"; Code[20])
        {
            TableRelation = "Shop Floor Employee"."No.";
        }
        field(14; "Active Employee user"; Code[20])
        {
            TableRelation = "Shop Floor Employee"."No.";
        }
        field(15; "Current Sequence"; Integer)
        {

        }
        field(16; "XActive Employee user"; Code[20])
        {
            TableRelation = "Shop Floor Employee"."No.";
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }

    }

    trigger OnInsert()
    var
        ShopFloorSetup: Record "Shop Floor Setup";
        NoSeriesMgt: Codeunit "No. Series";
    begin
        ShopFloorSetup.Get();
        ShopFloorSetup.TestField("Shop Floor Employee Nos.");
        NoSeriesMgt.AreRelated(ShopFloorSetup."Shop Floor Employee Nos.", xRec."No.");
    end;

    procedure GetByUser(UserID: Code[50]): Boolean
    begin
        Reset();
        SetRange("User ID", UserID);
        exit(FindFirst());
    end;

    procedure GetEmployeeWorkCenter()
    var
        shopEmployee: Record "Shop Floor Employee";
        shopEmployeeGrp: Record "Shop Floor Employee group";
        workcenters: Record "Work Center";
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
    begin
        shopEmployee.Reset();
        shopEmployee.SetRange("No.", rec."Employee No.");
        if shopEmployee.FindFirst() then begin
            if shopEmployeeGrp.get(shopEmployee."Employee Group Code") then begin
                ProdOrderRoutingLine.SetView(shopEmployeeGrp."Dispatch Filter");
                if ProdOrderRoutingLine.FindFirst() then begin
                    rec."Work Center No." := ProdOrderRoutingLine."Work Center No.";
                    rec.Modify();
                end;
            end;

        end;

    end;
}