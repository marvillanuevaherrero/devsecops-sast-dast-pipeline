"""Intentionally insecure examples for isolated rule verification.

NEVER import or execute this file. Excluded from production scans.
"""
import subprocess


def unsafe_expression(user_input):
    return eval(user_input)


def unsafe_command(command):
    return subprocess.run(command, shell=True)
