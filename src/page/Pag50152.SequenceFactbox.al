page 50152 "Employee Sequence FactBox"
{
    Caption = 'Employee Sequence';
    PageType = CardPart;
    SourceTable = "Employee Sequence Jobs";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Details)
            {
                

                field(sequence; Rec.sequence)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the sequence field.', Comment = '%';
                }
                field("Production Order No."; Rec."Production Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Production Order No. field.', Comment = '%';
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Item No. field.', Comment = '%';
                }
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
    begin
        
    end;
}