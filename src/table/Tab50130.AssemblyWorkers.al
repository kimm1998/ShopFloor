table 50130 AssemblyWorkers
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Primary Key"; Code[20])
        {
            DataClassification = SystemMetadata;
            Caption = 'Primary Key';
        }
        field(2; "Employee No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Employee No.';
            TableRelation = "Shop Floor Employee";
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetEmployeeWorkCenter;
            end;
        }
        field(3; "Employee Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Shop Floor Employee".Name where("No." = field("Employee No.")));
        }
        field(4; "Work Center No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Work Center No.';
            TableRelation = "Work Center";
        }
    }


    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

    trigger OnInsert()
    begin

    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

    procedure InitSetup()
    begin
        if "Primary Key" = '' then
            "Primary Key" := 'AssemblyWorkers';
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