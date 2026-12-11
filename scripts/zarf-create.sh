#!/bin/bash
zarf tools download-init

zarf dev find-images . -u
zarf package create . --confirm
