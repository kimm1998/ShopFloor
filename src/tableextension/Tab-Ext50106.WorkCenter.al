tableextension 50106 "Work Center Ext" extends "Work Center"
{
    fields
    {
        field(50100; "Scan Required"; Boolean)
        { }
        field(50101; "Assembly Work Center"; Boolean)
        { }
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
}