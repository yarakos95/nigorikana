#!/bin/bash

set -e

# スクリプトのあるディレクトリを基準にする
cd "$(dirname "$0")"

# 出力先ディレクトリを作成（存在する場合は何もしない）
mkdir -p tfm vf

pushd ./script
texlua nigori_make.lua
popd

for file in ./script/*.zvp; do
    [ -f "$file" ] || continue
    mv "$file" zvp/
done

# zvp内のすべてのzvpファイルを変換
for file in zvp/*.zvp; do
    # 該当ファイルが存在しない場合はスキップ
    [ -f "$file" ] || continue

    echo "Converting: $file"
    jfmutil zvp2vf --uptool "$file"
done

# 生成されたファイルを振り分ける
for file in ./*.tfm; do
    [ -f "$file" ] || continue
    mv "$file" tfm/
done

for file in ./*.vf; do
    [ -f "$file" ] || continue
    mv "$file" vf/
done

echo "Conversion completed."
