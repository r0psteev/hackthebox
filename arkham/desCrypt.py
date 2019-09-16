#!/usr/bin/python3

from Crypto.Cipher import DES
import binascii
import argparse
import hashlib
import hmac

BS = 8
pad = lambda s: s + (BS - len(s) % BS) * bytes([BS - len(s) % BS])
#unpad = lambda s: s[0:-s[-1]]
unpad = lambda s: s[0:-ord(s[-1])]

def decrypt(key, ciphertext):
    # defaults to ECB mode
    des = DES.new(key)
    plaintext = des.decrypt(ciphertext)
    if len(plaintext) % BS != 0:
        plaintext = unpad(des.decrypt(ciphertext))
    return plaintext

def encrypt(key, plaintext):
    # defaults to ECB mode
    des = DES.new(key)
    plaintext = pad(plaintext)
    cyphertext = des.encrypt(plaintext)
    return cyphertext

def unhmacSHA1(string):
    # hmacSHA1 code is 160 bits long (40 hexadecimal chars)
    # a hex char is 4bits
    # the hmacSHA1 code is appended to the end of the message
    # msg = [encrypted_body] + [hmacSHA1 code]
    # to perform a correct decryption, we need to extract the
    # the encrypted body before submitting it to the decrypt
    # function
    # bytes in array represent a entry a 0xhh, thus 
    # each entry in the array is 8 bits
    # taking out 20 of them gives 8 * 20  = 160 bits / 40 hex digits
    hmac = string[len(string)-20:]
    hmac = binascii.hexlify(hmac)
    print("HMAC ", end='')
    print(hmac)
    print("LEN ", end='')
    print(len(string[:-20]))
    return string[:-20]

# returns hmacSHA1 as a byte string
def hmacSHA1(string, key):
    key = bytes(key, 'UTF-8')
    digester = hmac.new(key, string, hashlib.sha1)
    hmac_code = digester.digest()
    hmac_x = binascii.hexlify(hmac_code)
    print(f'GENERATED HMAC= {hmac_x}')
    return hmac_code



def main():
    DESkey = 'JsF9876-'
    HMACkey = 'JsF9876-'
    parser = argparse.ArgumentParser()
    parser.add_argument('-d', '--decrypt', help="decrypt base64 encoded java object", action="store_true")
    parser.add_argument('-e', '--encrypt', help="encrypt base64 encoded java object", action="store_true")
    parser.add_argument('-i', '--input', help="input file", type=str)
    parser.add_argument('-o', '--output', help="output file", type=str)
    args = parser.parse_args()

    if not (args.input and args.output):
        print("[!] requires INPUT and OUTPUT file names")
        return

    infile = args.input
    outfile = args.output

    with open(infile, 'rb') as inputfile:
        with open(outfile, 'wb') as outputfile:
            iin = inputfile.read()
            if args.encrypt:
                enc = encrypt(DESkey, iin)
                enc += hmacSHA1(enc, HMACkey)
                outputfile.write(enc)
                print(f"[+] file encrypted !: saved to {outfile}")
            elif args.decrypt:
                iin = unhmacSHA1(iin)
                dec = decrypt(DESkey, iin)
                outputfile.write(dec)
                print(f"[+] file decrypted !: saved to {outfile}")
            else:
                print("[!] specify and operation to perform")

if __name__ == "__main__":
    main()
