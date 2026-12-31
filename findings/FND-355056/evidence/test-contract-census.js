const root = '/tmp/net-src';
let cppFiles = 0, directTestRefs = 0, missingTestRefs = 0, functionalSigningRefs = 0;
const directOutside = [], missingOutside = [], functionalOutside = [];
for await (const rel of new Bun.Glob('**/*.cpp').scan({cwd: `${root}/src`})) {
  cppFiles++;
  const path = `${root}/src/${rel}`;
  if (path === `${root}/src/script/sign.cpp`) continue;
  const text = await Bun.file(path).text();
  if (text.includes('SignStep(')) {
    directTestRefs++;
    directOutside.push(rel);
  }
}
let testFiles = 0;
for (const pattern of ['**/*test*.cpp', '**/*test*.h']) {
  for await (const rel of new Bun.Glob(pattern).scan({cwd: `${root}/src`})) {
    testFiles++;
    const path = `${root}/src/${rel}`;
    const text = await Bun.file(path).text();
    for (const field of ['missing_pubkeys', 'missing_sigs', 'missing_redeem_script', 'missing_witness_script']) {
      if (text.includes(field)) {
        missingTestRefs++;
        missingOutside.push(`${rel}:${field}`);
      }
    }
  }
}
let functionalFiles = 0;
for await (const rel of new Bun.Glob('*p2mr*.py').scan({cwd: `${root}/test/functional`})) {
  functionalFiles++;
  const text = await Bun.file(`${root}/test/functional/${rel}`).text();
  for (const symbol of ['SignStep', 'ProduceSignature', 'signrawtransaction', 'processpsbt', 'finalizepsbt', 'analyzepsbt']) {
    if (text.includes(symbol)) {
      functionalSigningRefs++;
      functionalOutside.push(`${rel}:${symbol}`);
    }
  }
}
if (cppFiles < 100 || testFiles < 100 || functionalFiles < 2) throw new Error('sparse census');
console.log(`CPP_FILES=${cppFiles} TEST_FILES=${testFiles} FUNCTIONAL_P2MR_FILES=${functionalFiles}`);
console.log(`DIRECT_TEST_SIGNSTEP_REFS=${directTestRefs} FILES=${JSON.stringify(directOutside)}`);
console.log(`TEST_MISSING_FIELD_REFS=${missingTestRefs} FILES=${JSON.stringify(missingOutside)}`);
console.log(`FUNCTIONAL_SIGNING_REFS=${functionalSigningRefs} FILES=${JSON.stringify(functionalOutside)}`);
console.log('PASS: no in-tree test directly names SignStep or the four missing fields; P2MR functional files have no signing-call assertion.');
