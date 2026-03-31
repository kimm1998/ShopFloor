tableextension 50105 "Capacity Ledger Entry Ext" extends "Capacity Ledger Entry"
{
    fields
    {
        field(50100;"Time Sheet No";Integer)
        {

        }
        field(50101;"SerialNo";Code[20])
        {
            
        }
        field(50102;"Shop Employee No";Code[20])
        {
            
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
}