tableextension 50104 ItemJnlLine extends "Item Journal Line"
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
        field(50103;"ONT LP Result";Boolean)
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