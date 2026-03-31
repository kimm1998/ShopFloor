tableextension 50102 IWKLPExt extends "IWX LP Header"
{
    fields
    {
        field(50100;Active;Boolean)
        {}
        field(50101;"Item No.";Code[20])
        {}
        field(50102;"ONT Source No";Code[20])
        {}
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