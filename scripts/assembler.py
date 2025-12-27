import re
import sys

# COMMAND [IN_FILE] [OUT_FILE]
args = sys.argv

if (len(args) < 3):
    raise Exception(
        "Missing arguments. The command must be in the following format: [IN_FILE] [OUT_FILE]")

in_file = args[1]
out_file = args[2]
# Change this to the instance name in Model sim
instance_name = "/cpu/id_memory_inst/mem"


INST_OP_CODES = {
    "add":   "00000",
    "sub":   "00001",
    "and":   "00010",
    "swap":  "00011",
    "not":   "00100",
    "mov":   "00101",
    "inc":   "00110",
    "iadd":  "00111",
    "ldd":   "01000",
    "std":   "01001",
    "ldm":   "01010",
    "push":  "01011",
    "pop":   "01100",
    "out":   "01101",
    "in":    "01110",
    "jz":    "01111",
    "jn":    "10000",
    "jc":    "10001",
    "jmp":   "10010",
    "call":  "10011",
    "rti":   "10100",
    "int0": "10101",
    "int1": "10110",
    "int2": "10111",
    "hlt":   "11000",
    "setc":  "11001",
    "ret":   "11010",
    "nop":   "11011"
}

IMMEDIATE_1OP_INSTRUCTIONS = ["jz", "jn", "jc", "jmp", "call"]
OFFSET_INSTRUCTIONS = ["ldd", "std"]
IMMEDIATE_INSTRUCTIONS = IMMEDIATE_1OP_INSTRUCTIONS + \
    OFFSET_INSTRUCTIONS + ["ldm", "iadd"]
MAX_IMM = 2 ** 32 - 1
ADDRESS_MAX = 2 ** 18


def output_instruction(sections: list[str]):
    bits = 0

    for section in sections:
        bits = bits + len(section)

    return "".join(sections) + (32 - bits) * "0"


def get_immediate(imm_value: str):
    imm_value = int(imm_value, 16)

    return format(imm_value, "032b")


def is_hex(value: str):
    try:
        int(value, 16)
        return True
    except:
        return False


def get_reg(reg_input: str):
    if (not reg_input.startswith("r")):
        raise Exception("Invalid register format")

    reg_address = int(reg_input[1:])

    if (reg_address > 7):
        raise Exception("Out of range register address")

    return format(reg_address, "03b")


output = [format(0, "032b")] * 4 + ["?"] * (ADDRESS_MAX - 4)
labels = {}


with open(in_file, "r") as f:
    lines = f.readlines()

    instruction_index = 4

    for line in lines:
        if (line.startswith("#") or line.strip() == ""):
            continue

        line = line.split("#")[0].lower()

        location_match = re.search(
            r'\.(?P<location_type>\w+) (?P<address_value>\w+)', line)

        if (location_match):
            location_type = location_match.group("location_type")
            address_value = location_match.group("address_value")

            match location_type:
                case "start":
                    output[0] = get_immediate(address_value)
                case "hw_int":
                    output[1] = get_immediate(address_value)
                case "int0":
                    output[2] = get_immediate(address_value)
                case "int1":
                    output[3] = get_immediate(address_value)
                case "org":
                    instruction_index = int(get_immediate(address_value), 2)
            continue

        location_use_match = re.search(
            r'\.(?P<location_use_type>\w+)', line)
        if (location_use_match):
            location_use_type = location_use_match.group("location_use_type")
            match location_use_type:
                case "start":
                    instruction_index = int(output[0], 2)
                case "hw_int":
                    instruction_index = int(output[1], 2)
                case "int0":
                    instruction_index = int(output[2], 2)
                case "int1":
                    instruction_index = int(output[3], 2)
            continue

        label_match = re.search(r'^(?P<label>\w+):', line)

        if (label_match):
            label = label_match.group("label")
            labels[label.lower()] = instruction_index
            output[instruction_index] = line.split(":")[1].strip()
        else:
            output[instruction_index] = line.strip()

        sections = re.findall(r"\w+", output[instruction_index])
        instruction = [item.lower() for item in sections][0]
        if (instruction in IMMEDIATE_INSTRUCTIONS):
            instruction_index = instruction_index + 1
        instruction_index = instruction_index + 1

    output_index = 0

    while output_index < ADDRESS_MAX:
        if (output[output_index] == "?"):
            output[output_index] = output_instruction([INST_OP_CODES['nop']])
            output_index = output_index + 1
            continue

        if (is_hex(output[output_index])):
            output[output_index] = get_immediate(output[output_index])
            output_index = output_index + 1
            continue

        sections = re.findall(r"-?\w+", output[output_index])
        sections = [item.lower() for item in sections]

        match len(sections):
            case 1:
                instruction, = sections
                if (instruction not in INST_OP_CODES):
                    raise Exception(
                        f"Invalid instruction: {instruction}", output_index)

                output[output_index] = output_instruction(
                    [INST_OP_CODES[instruction]])
            case 2:
                instruction, operand = sections

                if (instruction != "int" and instruction not in INST_OP_CODES):
                    raise Exception(f"Invalid instruction {instruction}")

                if (instruction == "int"):
                    output[output_index] = output_instruction(
                        [INST_OP_CODES[instruction + " " + operand]])
                    pass
                elif (instruction in IMMEDIATE_1OP_INSTRUCTIONS):
                    output[output_index] = output_instruction(
                        [INST_OP_CODES[instruction]])
                    output_index = output_index + 1
                    output[output_index] = get_immediate(operand)
                else:
                    output[output_index] = output_instruction(
                        [INST_OP_CODES[instruction], get_reg("r0"), get_reg(operand)])
            case 3:
                instruction, operand1, operand2 = sections

                if (instruction not in INST_OP_CODES):
                    raise Exception(f"Invalid instruction {instruction}")

                if (instruction == "ldm"):
                    output[output_index] = output_instruction(
                        [INST_OP_CODES[instruction], get_reg("r0"), get_reg(operand1)])
                    output_index = output_index + 1
                    output[output_index] = get_immediate(operand2)
                else:
                    output[output_index] = output_instruction(
                        [INST_OP_CODES[instruction], get_reg(operand1),  get_reg(operand2)])
            case 4:
                instruction, operand1, operand2, operand3 = sections

                if (instruction not in INST_OP_CODES):
                    raise Exception(f"Invalid instruction {instruction}")

                if (instruction == "iadd"):
                    output[output_index] = output_instruction([INST_OP_CODES[instruction],
                                                               get_reg(operand2), get_reg("r0"), get_reg(operand1)])
                    output_index = output_index + 1
                    output[output_index] = get_immediate(operand3)
                elif (instruction in OFFSET_INSTRUCTIONS):
                    output[output_index] = output_instruction([INST_OP_CODES[instruction], get_reg(
                        operand3), get_reg(operand1)])
                    output_index = output_index + 1
                    output[output_index] = get_immediate(operand2)
                else:
                    output[output_index] = output_instruction([INST_OP_CODES[instruction], get_reg(
                        operand2), get_reg(operand3), get_reg(operand1)])

            case _:
                print("INVALID INSTRUCTION")

        output_index = output_index + 1


with open(out_file, "w") as f:
    f.write("// instance=" + instance_name + "\n")
    f.write("// format=mti addressradix=h dataradix=s version 1.0 wordsperline=1\n")

    for index in range(ADDRESS_MAX):
        address = format(index, "8x")
        line = output_instruction(INST_OP_CODES["nop"])
        if (index < len(output)):
            line = output[index]
        data = format(int(line, 2), "032b")
        f.write(address + ": " + data + "\n")
