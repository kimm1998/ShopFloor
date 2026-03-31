tableextension 50101 ItemExt extends Item
{
    fields
    {
        field(50100; "Raw Production"; Boolean)
        { }
        field(50101; "Output to License Plate"; Boolean)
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