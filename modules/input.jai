next_line :: (text: *string) -> string {
    found, line, rest := split_from_left(text.*, #char "\n");
    if found {text.* = rest; return line;}
    return "";
}

read_input_by_args :: () -> string {
    Args :: struct {
        sample: bool;
    }
    success_args, args, is_set, free_args := parse_arguments(Args);
    if !success_args exit(1);

    input, success := read_entire_file(ifx args.sample "sample.txt" else "input.txt");
    assert(success);
    return input;
}

#import "Basic";
#import "File";
#import "String";
#import "Command_Line";
