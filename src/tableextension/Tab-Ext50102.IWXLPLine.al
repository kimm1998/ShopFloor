tableextension 50103 "IWX LP Line Ext" extends "IWX LP Line"
{
    fields
    {
        field(50100; Active; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("IWX LP Header".Active where("No." = field("License Plate No.")));
        }
        field(50101; "Source No"; Code[20])
        { 
            FieldClass = FlowField;
            CalcFormula = lookup("IWX LP Header"."ONT Source No" where("No." = field("License Plate No.")));
        }
    }


    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

    trigger OnAfterInsert()
    var
        myInt: Integer;
        LPHeader: Record "IWX LP Header";
    begin
        LPHeader.Reset();
        LPHeader.SetRange("No.", Rec."License Plate No.");
        if LPHeader.FindFirst() then begin
            // Rec.Validate("Source No", LPHeader."ONT Source No");
            // Rec.Validate(Active, LPHeader.Active);
            // Rec.Modify();
        end;


    end;
}