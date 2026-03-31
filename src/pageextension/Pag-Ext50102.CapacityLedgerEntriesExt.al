pageextension 50102 "Capacity Ledger Entries Ext" extends "Capacity Ledger Entries"
{
    layout
    {
        addafter(Description)
        {
            
            field("Time Sheet No"; Rec."Time Sheet No")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Time Sheet No field.', Comment = '%';
            }
            field(SerialNo; Rec.SerialNo)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the SerialNo field.', Comment = '%';
            }
            field("Shop Employee No"; Rec."Shop Employee No")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Shop Employee No field.', Comment = '%';
            }
        }
    }
    
    actions
    {

    }
    
    var
        myInt: Integer;
}